import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/inventory_model.dart';

class InventoryRemoteDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const _products = 'products';
  static const _logs = 'inventory_logs';

  Stream<List<InventoryItem>> watchInventory() {
    return _db.collection(_products).orderBy('name').snapshots().map((snap) {
      return snap.docs.map((doc) {
        final d = doc.data();
        return InventoryItem(
          productId: doc.id,
          productName: d['name'] as String? ?? '',
          category: d['category'] as String? ?? '',
          currentStock: d['stock'] as int? ?? 0,
          minimumStock: d['minimumStock'] as int? ?? 10,
          imageUrl: d['imageUrl'] as String?,
        );
      }).toList();
    });
  }

  Future<List<StockMovement>> getLogs({String? productId, int limit = 50}) async {
    Query query = _db.collection(_logs).orderBy('timestamp', descending: true).limit(limit);
    if (productId != null) query = query.where('productId', isEqualTo: productId);
    final snap = await query.get();
    return snap.docs.map((doc) {
      final d = doc.data() as Map<String, dynamic>;
      return StockMovement(
        id: doc.id,
        productId: d['productId'] as String,
        productName: d['productName'] as String,
        type: _parseType(d['movementType'] as String),
        quantity: d['quantity'] as int,
        reason: d['reason'] as String? ?? '',
        date: d['timestamp'] is Timestamp
            ? (d['timestamp'] as Timestamp).toDate()
            : DateTime.now(),
      );
    }).toList();
  }

  Future<void> recordMovement({
    required String productId,
    required String productName,
    required MovementType type,
    required int quantity,
    required String reason,
    required String staffId,
    required String staffName,
  }) async {
    final batch = _db.batch();

    // Write inventory log
    final logRef = _db.collection(_logs).doc();
    batch.set(logRef, {
      'productId': productId,
      'productName': productName,
      'movementType': type.name,
      'quantity': quantity,
      'reason': reason,
      'staffId': staffId,
      'staffName': staffName,
      'timestamp': Timestamp.now(),
    });

    // Update product stock
    final productRef = _db.collection(_products).doc(productId);
    final delta = type == MovementType.stockIn ? quantity : -quantity;
    batch.update(productRef, {
      'stock': FieldValue.increment(delta),
      'updatedAt': Timestamp.now(),
    });

    await batch.commit();
  }

  MovementType _parseType(String value) {
    return switch (value) {
      'stockOut' => MovementType.stockOut,
      _ => MovementType.stockIn,
    };
  }
}

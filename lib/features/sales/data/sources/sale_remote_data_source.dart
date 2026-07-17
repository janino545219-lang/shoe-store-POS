import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/sale_model.dart';
import '../../../pos/models/cart_item_model.dart';
import '../../../pos/models/order_model.dart';

class SaleRemoteDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  static const _sales = 'sales';
  static const _products = 'products';
  static const _logs = 'inventory_logs';
  static const _counters = 'counters';

  Stream<List<SaleModel>> watchSales() {
    return _db
        .collection(_sales)
        .orderBy('createdAt', descending: true)
        .snapshots()
        .map((s) => s.docs.map(_saleFromDoc).toList());
  }

  Future<List<SaleModel>> getSales({DateTime? from, DateTime? to}) async {
    Query query = _db.collection(_sales).orderBy('createdAt', descending: true);
    if (from != null) query = query.where('createdAt', isGreaterThanOrEqualTo: Timestamp.fromDate(from));
    if (to != null) query = query.where('createdAt', isLessThanOrEqualTo: Timestamp.fromDate(to));
    final snap = await query.get();
    return snap.docs.map(_saleFromDoc).toList();
  }

  Future<SaleModel?> getSaleById(String id) async {
    final doc = await _db.collection(_sales).doc(id).get();
    if (!doc.exists) return null;
    final itemsSnap = await _db.collection(_sales).doc(id).collection('items').get();
    final items = itemsSnap.docs.map((d) {
      final data = d.data();
      return SaleItem(
        productId: data['productId'] as String? ?? '',
        productName: data['productName'] as String? ?? '',
        price: (data['price'] as num).toDouble(),
        quantity: data['quantity'] as int? ?? 1,
      );
    }).toList();
    return _saleFromDoc(doc, items: items);
  }

  Future<OrderModel> createSale({
    required String cashierId,
    required String cashierName,
    required List<CartItem> items,
    required DiscountType discountType,
    required PaymentMethod paymentMethod,
    required double amountPaid,
  }) async {
    final invoiceNumber = await _generateInvoiceNumber();
    final now = DateTime.now();
    final nowTs = Timestamp.fromDate(now);

    final subtotal = items.fold(0.0, (s, i) => s + i.subtotal);
    final discountAmount = subtotal * discountType.rate;
    final afterDiscount = subtotal - discountAmount;
    final tax = afterDiscount * 0.12;
    final grandTotal = afterDiscount + tax;
    final changeAmount = paymentMethod == PaymentMethod.cash
        ? (amountPaid - grandTotal).clamp(0, double.infinity).toDouble()
        : 0.0;

    final saleRef = _db.collection(_sales).doc();
    final batch = _db.batch();

    // Sale document
    batch.set(saleRef, {
      'invoiceNumber': invoiceNumber,
      'cashierId': cashierId,
      'cashierName': cashierName,
      'subtotal': subtotal,
      'discountType': discountType.name,
      'discountAmount': discountAmount,
      'tax': tax,
      'grandTotal': grandTotal,
      'paymentMethod': paymentMethod.name,
      'amountPaid': amountPaid,
      'changeAmount': changeAmount,
      'status': 'completed',
      'createdAt': nowTs,
      'itemCount': items.fold(0, (s, i) => s + i.quantity),
    });

    // Sale items subcollection + stock deduction + inventory log
    for (final item in items) {
      // Sale item
      final itemRef = saleRef.collection('items').doc();
      batch.set(itemRef, {
        'saleId': saleRef.id,
        'productId': item.productId,
        'productName': item.name,
        'price': item.price,
        'quantity': item.quantity,
        'subtotal': item.subtotal,
      });

      // Deduct stock
      final productRef = _db.collection(_products).doc(item.productId);
      batch.update(productRef, {
        'stock': FieldValue.increment(-item.quantity),
        'updatedAt': nowTs,
      });

      // Inventory log
      final logRef = _db.collection(_logs).doc();
      batch.set(logRef, {
        'productId': item.productId,
        'productName': item.name,
        'movementType': 'stockOut',
        'quantity': item.quantity,
        'reason': 'POS Sale — $invoiceNumber',
        'staffId': cashierId,
        'staffName': cashierName,
        'timestamp': nowTs,
      });
    }

    await batch.commit();

    return OrderModel(
      id: saleRef.id,
      invoiceNumber: invoiceNumber,
      cashierName: cashierName,
      date: now,
      items: items,
      subtotal: subtotal,
      discountType: discountType,
      discountAmount: discountAmount,
      tax: tax,
      total: grandTotal,
      paymentMethod: paymentMethod,
      amountPaid: amountPaid,
      changeAmount: changeAmount,
      status: OrderStatus.completed,
    );
  }

  Future<String> _generateInvoiceNumber() async {
    final counterRef = _db.collection(_counters).doc('invoices');
    return _db.runTransaction((tx) async {
      final snap = await tx.get(counterRef);
      final count = snap.exists ? (snap.data()!['count'] as int) + 1 : 1;
      tx.set(counterRef, {'count': count});
      final dt = DateTime.now();
      final dateStr =
          '${dt.year}${dt.month.toString().padLeft(2, '0')}${dt.day.toString().padLeft(2, '0')}';
      return 'INV-$dateStr-${count.toString().padLeft(4, '0')}';
    });
  }

  SaleModel _saleFromDoc(DocumentSnapshot doc, {List<SaleItem> items = const []}) {
    final d = doc.data() as Map<String, dynamic>;
    return SaleModel(
      id: doc.id,
      invoiceNumber: d['invoiceNumber'] as String,
      date: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
      cashier: d['cashierName'] as String? ?? '',
      items: items,
      subtotal: (d['subtotal'] as num).toDouble(),
      tax: (d['tax'] as num).toDouble(),
      discount: (d['discountAmount'] as num?)?.toDouble() ?? 0,
      grandTotal: (d['grandTotal'] as num).toDouble(),
    );
  }
}

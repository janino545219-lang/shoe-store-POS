import 'dart:io';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../../../core/errors/exceptions.dart';
import '../../../../core/services/storage_service.dart';
import '../../models/product_model.dart';

class ProductRemoteDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;
  final StorageService _storage = StorageService();

  static const _col = 'products';

  Stream<List<ProductModel>> watchProducts() {
    return _db
        .collection(_col)
        .orderBy('name')
        .snapshots()
        .map((s) => s.docs.map(_fromDoc).toList());
  }

  Future<List<ProductModel>> getProducts() async {
    final snap = await _db.collection(_col).orderBy('name').get();
    return snap.docs.map(_fromDoc).toList();
  }

  Future<ProductModel?> getProductById(String id) async {
    final doc = await _db.collection(_col).doc(id).get();
    if (!doc.exists) return null;
    return _fromDoc(doc);
  }

  Future<ProductModel> addProduct(ProductModel product, {File? image}) async {
    try {
      final ref = _db.collection(_col).doc();
      final id = ref.id;
      String? imageUrl;
      if (image != null) imageUrl = await _storage.uploadProductImage(image, id);
      final now = Timestamp.now();
      await ref.set({
        'id': id,
        'name': product.name,
        'description': product.description,
        'category': product.category,
        'price': product.price,
        'cost': product.cost,
        'stock': product.stock,
        'imageUrl': imageUrl,
        'status': product.status.name,
        'createdAt': now,
        'updatedAt': now,
      });
      return _fromDoc(await ref.get());
    } catch (e) {
      throw FirestoreException('Failed to add product: $e');
    }
  }

  Future<ProductModel> updateProduct(ProductModel product, {File? newImage}) async {
    try {
      final ref = _db.collection(_col).doc(product.id);
      String? imageUrl = product.imageUrl;
      if (newImage != null) imageUrl = await _storage.uploadProductImage(newImage, product.id);
      await ref.update({
        'name': product.name,
        'description': product.description,
        'category': product.category,
        'price': product.price,
        'cost': product.cost,
        'stock': product.stock,
        'imageUrl': imageUrl,
        'status': product.status.name,
        'updatedAt': Timestamp.now(),
      });
      return _fromDoc(await ref.get());
    } catch (e) {
      throw FirestoreException('Failed to update product: $e');
    }
  }

  Future<void> deleteProduct(String id) async {
    await _db.collection(_col).doc(id).delete();
    await _storage.deleteProductImage(id);
  }

  Future<void> updateStock(String id, int newStock) async {
    await _db.collection(_col).doc(id).update({
      'stock': newStock,
      'updatedAt': Timestamp.now(),
    });
  }

  ProductModel _fromDoc(DocumentSnapshot doc) {
    final d = doc.data() as Map<String, dynamic>;
    return ProductModel(
      id: doc.id,
      name: d['name'] as String,
      description: d['description'] as String? ?? '',
      price: (d['price'] as num).toDouble(),
      cost: (d['cost'] as num?)?.toDouble() ?? 0,
      stock: d['stock'] as int? ?? 0,
      category: d['category'] as String? ?? '',
      imageUrl: d['imageUrl'] as String?,
      status: d['status'] == 'inactive' ? ProductStatus.inactive : ProductStatus.active,
      createdAt: d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now(),
    );
  }
}

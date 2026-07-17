import 'dart:io';
import '../../models/product_model.dart';

abstract class ProductRepository {
  Stream<List<ProductModel>> watchProducts();
  Future<List<ProductModel>> getProducts();
  Future<ProductModel?> getProductById(String id);
  Future<ProductModel> addProduct(ProductModel product, {File? image});
  Future<ProductModel> updateProduct(ProductModel product, {File? newImage});
  Future<void> deleteProduct(String id);
  Future<void> updateStock(String id, int newStock);
}

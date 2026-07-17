import 'dart:io';
import '../../domain/repositories/product_repository.dart';
import '../../models/product_model.dart';
import '../sources/product_remote_data_source.dart';

class ProductRepositoryImpl implements ProductRepository {
  final ProductRemoteDataSource _source;
  ProductRepositoryImpl(this._source);

  @override
  Stream<List<ProductModel>> watchProducts() => _source.watchProducts();

  @override
  Future<List<ProductModel>> getProducts() => _source.getProducts();

  @override
  Future<ProductModel?> getProductById(String id) => _source.getProductById(id);

  @override
  Future<ProductModel> addProduct(ProductModel product, {File? image}) =>
      _source.addProduct(product, image: image);

  @override
  Future<ProductModel> updateProduct(ProductModel product, {File? newImage}) =>
      _source.updateProduct(product, newImage: newImage);

  @override
  Future<void> deleteProduct(String id) => _source.deleteProduct(id);

  @override
  Future<void> updateStock(String id, int newStock) =>
      _source.updateStock(id, newStock);
}

import 'dart:io';
import 'package:equatable/equatable.dart';
import '../../models/product_model.dart';

abstract class ProductEvent extends Equatable {
  const ProductEvent();
  @override
  List<Object?> get props => [];
}

class LoadProducts extends ProductEvent {
  const LoadProducts();
}

class WatchProducts extends ProductEvent {
  const WatchProducts();
}

class AddProduct extends ProductEvent {
  final ProductModel product;
  final File? image;
  const AddProduct(this.product, {this.image});
  @override
  List<Object?> get props => [product];
}

class UpdateProduct extends ProductEvent {
  final ProductModel product;
  final File? newImage;
  const UpdateProduct(this.product, {this.newImage});
  @override
  List<Object?> get props => [product];
}

class DeleteProduct extends ProductEvent {
  final String productId;
  const DeleteProduct(this.productId);
  @override
  List<Object?> get props => [productId];
}

class ProductsUpdated extends ProductEvent {
  final List<ProductModel> products;
  const ProductsUpdated(this.products);
  @override
  List<Object?> get props => [products];
}

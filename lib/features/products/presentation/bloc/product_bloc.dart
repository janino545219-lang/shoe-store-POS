import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/product_repository.dart';
import '../../models/product_model.dart';
import 'product_event.dart';
import 'product_state.dart';

export 'product_event.dart';
export 'product_state.dart';

class ProductBloc extends Bloc<ProductEvent, ProductState> {
  final ProductRepository _repo;
  StreamSubscription<List<ProductModel>>? _productsSub;

  ProductBloc(this._repo) : super(const ProductInitial()) {
    on<WatchProducts>(_onWatch);
    on<LoadProducts>(_onLoad);
    on<AddProduct>(_onAdd);
    on<UpdateProduct>(_onUpdate);
    on<DeleteProduct>(_onDelete);
    on<ProductsUpdated>(_onUpdated);
  }

  Future<void> _onWatch(WatchProducts event, Emitter<ProductState> emit) async {
    emit(const ProductLoading());
    await _productsSub?.cancel();
    _productsSub = _repo.watchProducts().listen(
      (products) => add(ProductsUpdated(products)),
      onError: (e) => emit(ProductError(e.toString())),
    );
  }

  Future<void> _onLoad(LoadProducts event, Emitter<ProductState> emit) async {
    emit(const ProductLoading());
    try {
      final products = await _repo.getProducts();
      emit(ProductLoaded(products));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onAdd(AddProduct event, Emitter<ProductState> emit) async {
    emit(const ProductOperationLoading());
    try {
      await _repo.addProduct(event.product, image: event.image);
      emit(const ProductOperationSuccess('Product added successfully'));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onUpdate(UpdateProduct event, Emitter<ProductState> emit) async {
    emit(const ProductOperationLoading());
    try {
      await _repo.updateProduct(event.product, newImage: event.newImage);
      emit(const ProductOperationSuccess('Product updated successfully'));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  Future<void> _onDelete(DeleteProduct event, Emitter<ProductState> emit) async {
    emit(const ProductOperationLoading());
    try {
      await _repo.deleteProduct(event.productId);
      emit(const ProductOperationSuccess('Product deleted successfully'));
    } catch (e) {
      emit(ProductError(e.toString()));
    }
  }

  void _onUpdated(ProductsUpdated event, Emitter<ProductState> emit) {
    emit(ProductLoaded(event.products));
  }

  @override
  Future<void> close() {
    _productsSub?.cancel();
    return super.close();
  }
}

import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/repositories/sale_repository.dart';
import '../../models/sale_model.dart';
import 'sales_event.dart';
import 'sales_state.dart';

export 'sales_event.dart';
export 'sales_state.dart';

class SalesBloc extends Bloc<SalesEvent, SalesState> {
  final SaleRepository _repo;
  StreamSubscription<List<SaleModel>>? _salesSub;

  SalesBloc(this._repo) : super(const SalesInitial()) {
    on<WatchSales>(_onWatch);
    on<LoadSales>(_onLoad);
    on<LoadSaleById>(_onLoadById);
    on<SalesUpdated>(_onUpdated);
  }

  Future<void> _onWatch(WatchSales event, Emitter<SalesState> emit) async {
    emit(const SalesLoading());
    await _salesSub?.cancel();
    _salesSub = _repo.watchSales().listen(
      (sales) => add(SalesUpdated(sales)),
      onError: (e) => emit(SalesError(e.toString())),
    );
  }

  Future<void> _onLoad(LoadSales event, Emitter<SalesState> emit) async {
    emit(const SalesLoading());
    try {
      final sales = await _repo.getSales();
      emit(SalesLoaded(sales));
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }

  Future<void> _onLoadById(LoadSaleById event, Emitter<SalesState> emit) async {
    emit(const SalesLoading());
    try {
      final sale = await _repo.getSaleById(event.saleId);
      if (sale != null) {
        emit(SaleDetailLoaded(sale));
      } else {
        emit(const SalesError('Sale not found'));
      }
    } catch (e) {
      emit(SalesError(e.toString()));
    }
  }

  void _onUpdated(SalesUpdated event, Emitter<SalesState> emit) {
    emit(SalesLoaded(event.sales));
  }

  @override
  Future<void> close() {
    _salesSub?.cancel();
    return super.close();
  }
}

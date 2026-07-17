import 'package:equatable/equatable.dart';
import '../../models/sale_model.dart';

abstract class SalesEvent extends Equatable {
  const SalesEvent();
  @override
  List<Object?> get props => [];
}

class WatchSales extends SalesEvent {
  const WatchSales();
}

class LoadSales extends SalesEvent {
  const LoadSales();
}

class LoadSaleById extends SalesEvent {
  final String saleId;
  const LoadSaleById(this.saleId);
  @override
  List<Object?> get props => [saleId];
}

class SalesUpdated extends SalesEvent {
  final List<SaleModel> sales;
  const SalesUpdated(this.sales);
  @override
  List<Object?> get props => [sales];
}

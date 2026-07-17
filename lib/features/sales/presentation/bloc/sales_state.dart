import 'package:equatable/equatable.dart';
import '../../models/sale_model.dart';

abstract class SalesState extends Equatable {
  const SalesState();
  @override
  List<Object?> get props => [];
}

class SalesInitial extends SalesState {
  const SalesInitial();
}

class SalesLoading extends SalesState {
  const SalesLoading();
}

class SalesLoaded extends SalesState {
  final List<SaleModel> sales;
  const SalesLoaded(this.sales);
  @override
  List<Object?> get props => [sales];
}

class SaleDetailLoaded extends SalesState {
  final SaleModel sale;
  const SaleDetailLoaded(this.sale);
  @override
  List<Object?> get props => [sale];
}

class SalesError extends SalesState {
  final String message;
  const SalesError(this.message);
  @override
  List<Object?> get props => [message];
}

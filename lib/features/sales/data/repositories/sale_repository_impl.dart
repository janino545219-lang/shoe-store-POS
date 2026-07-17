import '../../../pos/models/cart_item_model.dart';
import '../../../pos/models/order_model.dart';
import '../../domain/repositories/sale_repository.dart';
import '../../models/sale_model.dart';
import '../sources/sale_remote_data_source.dart';

class SaleRepositoryImpl implements SaleRepository {
  final SaleRemoteDataSource _source;
  SaleRepositoryImpl(this._source);

  @override
  Stream<List<SaleModel>> watchSales() => _source.watchSales();

  @override
  Future<List<SaleModel>> getSales({DateTime? from, DateTime? to}) =>
      _source.getSales(from: from, to: to);

  @override
  Future<SaleModel?> getSaleById(String id) => _source.getSaleById(id);

  @override
  Future<OrderModel> createSale({
    required String cashierId,
    required String cashierName,
    required List<CartItem> items,
    required DiscountType discountType,
    required PaymentMethod paymentMethod,
    required double amountPaid,
  }) =>
      _source.createSale(
        cashierId: cashierId,
        cashierName: cashierName,
        items: items,
        discountType: discountType,
        paymentMethod: paymentMethod,
        amountPaid: amountPaid,
      );
}

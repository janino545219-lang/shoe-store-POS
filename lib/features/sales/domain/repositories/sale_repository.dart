import '../../models/sale_model.dart';
import '../../../pos/models/cart_item_model.dart';
import '../../../pos/models/order_model.dart';

abstract class SaleRepository {
  Stream<List<SaleModel>> watchSales();
  Future<List<SaleModel>> getSales({DateTime? from, DateTime? to});
  Future<SaleModel?> getSaleById(String id);

  /// Creates a sale, deducts stock, writes inventory logs.
  /// Returns the completed OrderModel to display on the receipt screen.
  Future<OrderModel> createSale({
    required String cashierId,
    required String cashierName,
    required List<CartItem> items,
    required DiscountType discountType,
    required PaymentMethod paymentMethod,
    required double amountPaid,
  });
}

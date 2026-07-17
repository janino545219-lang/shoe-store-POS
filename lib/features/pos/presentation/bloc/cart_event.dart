import 'package:equatable/equatable.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_model.dart';

abstract class CartEvent extends Equatable {
  const CartEvent();
  @override
  List<Object?> get props => [];
}

class AddToCart extends CartEvent {
  final CartItem item;
  const AddToCart(this.item);
  @override
  List<Object?> get props => [item];
}

class RemoveFromCart extends CartEvent {
  final String productId;
  const RemoveFromCart(this.productId);
  @override
  List<Object?> get props => [productId];
}

class UpdateCartItemQuantity extends CartEvent {
  final String productId;
  final int quantity;
  const UpdateCartItemQuantity(this.productId, this.quantity);
  @override
  List<Object?> get props => [productId, quantity];
}

class SetDiscount extends CartEvent {
  final DiscountType discountType;
  const SetDiscount(this.discountType);
  @override
  List<Object?> get props => [discountType];
}

class SetPaymentMethod extends CartEvent {
  final PaymentMethod method;
  const SetPaymentMethod(this.method);
  @override
  List<Object?> get props => [method];
}

class SetAmountPaid extends CartEvent {
  final double amount;
  const SetAmountPaid(this.amount);
  @override
  List<Object?> get props => [amount];
}

class CheckoutCart extends CartEvent {
  final String cashierId;
  final String cashierName;
  const CheckoutCart({required this.cashierId, required this.cashierName});
  @override
  List<Object?> get props => [cashierId, cashierName];
}

class ClearCart extends CartEvent {
  const ClearCart();
}

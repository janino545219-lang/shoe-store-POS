import 'package:equatable/equatable.dart';
import '../../models/cart_item_model.dart';
import '../../models/order_model.dart';

const double _kTaxRate = 0.12;

abstract class CartState extends Equatable {
  const CartState();
  @override
  List<Object?> get props => [];
}

class CartData extends CartState {
  final List<CartItem> items;
  final DiscountType discountType;
  final PaymentMethod paymentMethod;
  final double amountPaid;

  const CartData({
    this.items = const [],
    this.discountType = DiscountType.none,
    this.paymentMethod = PaymentMethod.cash,
    this.amountPaid = 0,
  });

  double get subtotal => items.fold(0, (sum, i) => sum + i.subtotal);
  double get discountAmount => subtotal * discountType.rate;
  double get afterDiscount => subtotal - discountAmount;
  double get tax => afterDiscount * _kTaxRate;
  double get total => afterDiscount + tax;
  double get change => amountPaid - total;
  int get itemCount => items.fold(0, (sum, i) => sum + i.quantity);
  bool get isEmpty => items.isEmpty;

  CartData copyWith({
    List<CartItem>? items,
    DiscountType? discountType,
    PaymentMethod? paymentMethod,
    double? amountPaid,
  }) {
    return CartData(
      items: items ?? this.items,
      discountType: discountType ?? this.discountType,
      paymentMethod: paymentMethod ?? this.paymentMethod,
      amountPaid: amountPaid ?? this.amountPaid,
    );
  }

  @override
  List<Object?> get props => [items, discountType, paymentMethod, amountPaid];
}

class CartCheckoutLoading extends CartState {
  const CartCheckoutLoading();
}

class CartCheckoutSuccess extends CartState {
  final OrderModel order;
  const CartCheckoutSuccess(this.order);
  @override
  List<Object?> get props => [order];
}

class CartCheckoutError extends CartState {
  final String message;
  const CartCheckoutError(this.message);
  @override
  List<Object?> get props => [message];
}

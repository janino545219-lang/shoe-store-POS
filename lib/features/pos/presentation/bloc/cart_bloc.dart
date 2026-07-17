import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../sales/domain/repositories/sale_repository.dart';
import '../../models/cart_item_model.dart';
import 'cart_event.dart';
import 'cart_state.dart';

export 'cart_event.dart';
export 'cart_state.dart';

class CartBloc extends Bloc<CartEvent, CartState> {
  final SaleRepository _saleRepo;

  CartBloc(this._saleRepo) : super(const CartData()) {
    on<AddToCart>(_onAdd);
    on<RemoveFromCart>(_onRemove);
    on<UpdateCartItemQuantity>(_onUpdateQty);
    on<SetDiscount>(_onSetDiscount);
    on<SetPaymentMethod>(_onSetPayment);
    on<SetAmountPaid>(_onSetAmountPaid);
    on<CheckoutCart>(_onCheckout);
    on<ClearCart>(_onClear);
  }

  CartData get _cart => state is CartData ? state as CartData : const CartData();

  void _onAdd(AddToCart event, Emitter<CartState> emit) {
    final items = List<CartItem>.from(_cart.items);
    final idx = items.indexWhere((i) => i.productId == event.item.productId);
    if (idx >= 0) {
      items[idx] = items[idx].copyWith(quantity: items[idx].quantity + event.item.quantity);
    } else {
      items.add(event.item);
    }
    emit(_cart.copyWith(items: items));
  }

  void _onRemove(RemoveFromCart event, Emitter<CartState> emit) {
    final items = _cart.items.where((i) => i.productId != event.productId).toList();
    emit(_cart.copyWith(items: items));
  }

  void _onUpdateQty(UpdateCartItemQuantity event, Emitter<CartState> emit) {
    if (event.quantity <= 0) {
      add(RemoveFromCart(event.productId));
      return;
    }
    final items = _cart.items.map((i) {
      return i.productId == event.productId ? i.copyWith(quantity: event.quantity) : i;
    }).toList();
    emit(_cart.copyWith(items: items));
  }

  void _onSetDiscount(SetDiscount event, Emitter<CartState> emit) {
    emit(_cart.copyWith(discountType: event.discountType));
  }

  void _onSetPayment(SetPaymentMethod event, Emitter<CartState> emit) {
    emit(_cart.copyWith(paymentMethod: event.method));
  }

  void _onSetAmountPaid(SetAmountPaid event, Emitter<CartState> emit) {
    emit(_cart.copyWith(amountPaid: event.amount));
  }

  Future<void> _onCheckout(CheckoutCart event, Emitter<CartState> emit) async {
    final cart = _cart;
    if (cart.isEmpty) return;
    emit(const CartCheckoutLoading());
    try {
      final order = await _saleRepo.createSale(
        cashierId: event.cashierId,
        cashierName: event.cashierName,
        items: cart.items,
        discountType: cart.discountType,
        paymentMethod: cart.paymentMethod,
        amountPaid: cart.amountPaid,
      );
      emit(CartCheckoutSuccess(order));
    } catch (e) {
      emit(CartCheckoutError(e.toString()));
    }
  }

  void _onClear(ClearCart event, Emitter<CartState> emit) {
    emit(const CartData());
  }
}

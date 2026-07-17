import 'dart:math';
import 'package:flutter/foundation.dart';
import '../models/cart_item_model.dart';
import '../models/order_model.dart';
import 'order_service.dart';

class CartController extends ChangeNotifier {
  static final CartController _instance = CartController._();
  factory CartController() => _instance;
  CartController._();

  final List<CartItem> _items = [];
  DiscountType _discountType = DiscountType.none;

  // ── Getters ────────────────────────────────────────────────────────────────

  List<CartItem> get items => List.unmodifiable(_items);
  DiscountType get discountType => _discountType;
  bool get isEmpty => _items.isEmpty;
  int get itemCount => _items.fold(0, (s, i) => s + i.quantity);

  double get subtotal => _items.fold(0.0, (s, i) => s + i.subtotal);
  double get discountAmount => subtotal * _discountType.rate;
  double get afterDiscount => subtotal - discountAmount;
  double get tax => afterDiscount * 0.12;
  double get grandTotal => afterDiscount + tax;

  int quantityOf(String productId) {
    final idx = _items.indexWhere((i) => i.productId == productId);
    return idx >= 0 ? _items[idx].quantity : 0;
  }

  // ── Cart mutations ─────────────────────────────────────────────────────────

  void addItem({
    required String productId,
    required String name,
    required double price,
  }) {
    final idx = _items.indexWhere((i) => i.productId == productId);
    if (idx >= 0) {
      _items[idx] = _items[idx].copyWith(quantity: _items[idx].quantity + 1);
    } else {
      _items.add(CartItem(
        id: '${productId}_${DateTime.now().millisecondsSinceEpoch}',
        productId: productId,
        name: name,
        price: price,
        quantity: 1,
      ));
    }
    notifyListeners();
  }

  void increment(String productId) {
    final idx = _items.indexWhere((i) => i.productId == productId);
    if (idx < 0) return;
    _items[idx] = _items[idx].copyWith(quantity: _items[idx].quantity + 1);
    notifyListeners();
  }

  void decrement(String productId) {
    final idx = _items.indexWhere((i) => i.productId == productId);
    if (idx < 0) return;
    if (_items[idx].quantity == 1) {
      _items.removeAt(idx);
    } else {
      _items[idx] = _items[idx].copyWith(quantity: _items[idx].quantity - 1);
    }
    notifyListeners();
  }

  void removeItem(String productId) {
    _items.removeWhere((i) => i.productId == productId);
    notifyListeners();
  }

  void clearCart() {
    _items.clear();
    _discountType = DiscountType.none;
    notifyListeners();
  }

  void setDiscount(DiscountType type) {
    _discountType = type;
    notifyListeners();
  }

  // ── Checkout ───────────────────────────────────────────────────────────────

  OrderModel checkout({
    required PaymentMethod paymentMethod,
    required double amountPaid,
  }) {
    final now = DateTime.now();
    final randomSuffix = (1000 + Random().nextInt(9000)).toString();
    final invoiceNum = 'INV-${now.year}-$randomSuffix';

    final order = OrderModel(
      id: 'ord-${now.millisecondsSinceEpoch}',
      invoiceNumber: invoiceNum,
      cashierName: 'Maria Santos',
      date: now,
      items: List<CartItem>.from(_items),
      subtotal: subtotal,
      discountType: _discountType,
      discountAmount: discountAmount,
      tax: tax,
      total: grandTotal,
      paymentMethod: paymentMethod,
      amountPaid: amountPaid,
      changeAmount: paymentMethod == PaymentMethod.cash
          ? (amountPaid - grandTotal).clamp(0, double.infinity)
          : 0,
      status: OrderStatus.completed,
    );

    OrderService().addOrder(order);
    clearCart();
    return order;
  }
}

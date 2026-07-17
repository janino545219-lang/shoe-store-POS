import 'package:flutter/foundation.dart';
import '../models/order_model.dart';

class OrderService extends ChangeNotifier {
  static final OrderService _instance = OrderService._();
  factory OrderService() => _instance;
  OrderService._();

  final List<OrderModel> _orders = [];

  List<OrderModel> get orders =>
      List.unmodifiable(_orders.toList().reversed.toList());

  void addOrder(OrderModel order) {
    _orders.add(order);
    notifyListeners();
  }

  List<OrderModel> getToday() {
    final today = DateTime.now();
    return orders.where((o) {
      return o.date.year == today.year &&
          o.date.month == today.month &&
          o.date.day == today.day;
    }).toList();
  }

  List<OrderModel> getRecent({int limit = 30}) {
    final today = DateTime.now();
    return orders
        .where((o) => !(o.date.year == today.year &&
            o.date.month == today.month &&
            o.date.day == today.day))
        .take(limit)
        .toList();
  }

  OrderModel? findById(String id) {
    try {
      return _orders.firstWhere((o) => o.id == id);
    } catch (_) {
      return null;
    }
  }

  double get todayRevenue {
    return getToday()
        .where((o) => o.status == OrderStatus.completed)
        .fold(0.0, (s, o) => s + o.total);
  }

  int get todayOrderCount => getToday().length;
}

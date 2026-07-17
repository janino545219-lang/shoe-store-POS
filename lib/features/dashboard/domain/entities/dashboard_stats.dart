import 'package:equatable/equatable.dart';

class DashboardStats extends Equatable {
  final double todayRevenue;
  final int todayOrders;
  final double monthRevenue;
  final int monthOrders;
  final int totalProducts;
  final int lowStockCount;
  final int outOfStockCount;

  const DashboardStats({
    required this.todayRevenue,
    required this.todayOrders,
    required this.monthRevenue,
    required this.monthOrders,
    required this.totalProducts,
    required this.lowStockCount,
    required this.outOfStockCount,
  });

  const DashboardStats.empty()
      : todayRevenue = 0,
        todayOrders = 0,
        monthRevenue = 0,
        monthOrders = 0,
        totalProducts = 0,
        lowStockCount = 0,
        outOfStockCount = 0;

  @override
  List<Object?> get props => [
        todayRevenue, todayOrders, monthRevenue, monthOrders,
        totalProducts, lowStockCount, outOfStockCount,
      ];
}

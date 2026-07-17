import 'dart:async';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../domain/entities/dashboard_stats.dart';

class DashboardRemoteDataSource {
  final FirebaseFirestore _db = FirebaseFirestore.instance;

  Stream<DashboardStats> watchStats() {
    final controller = StreamController<DashboardStats>();
    QuerySnapshot<Map<String, dynamic>>? latestSales;
    QuerySnapshot<Map<String, dynamic>>? latestProducts;

    void tryEmit() {
      if (latestSales == null || latestProducts == null) return;
      controller.add(_compute(latestSales!, latestProducts!));
    }

    final salesSub = _db
        .collection('sales')
        .orderBy('createdAt', descending: true)
        .snapshots()
        .listen((snap) {
      latestSales = snap;
      tryEmit();
    }, onError: controller.addError);

    final productsSub = _db
        .collection('products')
        .snapshots()
        .listen((snap) {
      latestProducts = snap;
      tryEmit();
    }, onError: controller.addError);

    controller.onCancel = () {
      salesSub.cancel();
      productsSub.cancel();
    };

    return controller.stream;
  }

  DashboardStats _compute(
    QuerySnapshot<Map<String, dynamic>> salesSnap,
    QuerySnapshot<Map<String, dynamic>> productsSnap,
  ) {
    final now = DateTime.now();
    final todayStart = DateTime(now.year, now.month, now.day);
    final monthStart = DateTime(now.year, now.month, 1);

    double todayRevenue = 0;
    int todayOrders = 0;
    double monthRevenue = 0;
    int monthOrders = 0;

    for (final doc in salesSnap.docs) {
      final d = doc.data();
      final createdAt = d['createdAt'] is Timestamp
          ? (d['createdAt'] as Timestamp).toDate()
          : DateTime.now();
      final total = (d['grandTotal'] as num?)?.toDouble() ?? 0;
      if (!createdAt.isBefore(monthStart)) {
        monthRevenue += total;
        monthOrders++;
      }
      if (!createdAt.isBefore(todayStart)) {
        todayRevenue += total;
        todayOrders++;
      }
    }

    int totalProducts = 0, lowStockCount = 0, outOfStockCount = 0;
    for (final doc in productsSnap.docs) {
      final d = doc.data();
      if (d['status'] == 'inactive') continue;
      totalProducts++;
      final stock = d['stock'] as int? ?? 0;
      if (stock == 0) {
        outOfStockCount++;
      } else if (stock < 10) {
        lowStockCount++;
      }
    }

    return DashboardStats(
      todayRevenue: todayRevenue,
      todayOrders: todayOrders,
      monthRevenue: monthRevenue,
      monthOrders: monthOrders,
      totalProducts: totalProducts,
      lowStockCount: lowStockCount,
      outOfStockCount: outOfStockCount,
    );
  }
}

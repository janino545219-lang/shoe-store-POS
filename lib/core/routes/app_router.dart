import 'dart:async';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/screens/splash_screen.dart';
import '../../features/auth/screens/login_screen.dart';
import '../../features/admin/dashboard/screens/admin_dashboard_screen.dart';
import '../../features/cashier/profile/screens/cashier_profile_screen.dart';
import '../../features/products/screens/product_list_screen.dart';
import '../../features/products/screens/product_details_screen.dart';
import '../../features/products/screens/add_edit_product_screen.dart';
import '../../features/inventory/screens/inventory_dashboard_screen.dart';
import '../../features/inventory/screens/stock_movement_screen.dart';
import '../../features/sales/screens/sales_list_screen.dart';
import '../../features/sales/screens/sales_detail_screen.dart';
import '../../features/categories/screens/category_screen.dart';
import '../../features/settings/screens/settings_screen.dart';
import '../../features/pos/models/order_model.dart';
import '../../features/pos/screens/pos_screen.dart';
import '../../features/pos/screens/checkout_screen.dart';
import '../../features/pos/screens/payment_screen.dart';
import '../../features/pos/screens/receipt_screen.dart';
import '../../features/orders/screens/order_history_screen.dart';
import '../../features/orders/screens/order_detail_screen.dart';
import '../../features/users/presentation/screens/user_management_screen.dart';

class AppRouter {
  AppRouter._();

  // ── Route constants ──────────────────────────────────────────────────────────
  static const String splash = '/';
  static const String login = '/login';
  static const String adminDashboard = '/admin-dashboard';
  static const String products = '/products';
  static const String addProduct = '/products/add';
  static const String inventory = '/inventory';
  static const String stockMovement = '/inventory/stock-movement';
  static const String sales = '/sales';
  static const String categories = '/categories';
  static const String adminSettings = '/admin/settings';
  static const String cashierPos = '/cashier-pos';
  static const String cashierProfile = '/cashier-profile';
  static const String checkout = '/checkout';
  static const String payment = '/payment';
  static const String receipt = '/receipt';
  static const String cashierOrders = '/cashier-orders';
  static const String orderHistory = '/cashier-orders';
  static const String userManagement = '/admin/users';

  static late GoRouter _router;
  static GoRouter get router => _router;

  static void init(AuthBloc authBloc) {
    final refreshListenable = _RouterRefreshStream(authBloc.stream);
    _router = GoRouter(
      initialLocation: splash,
      debugLogDiagnostics: false,
      refreshListenable: refreshListenable,
      redirect: (context, state) {
        final loc = state.matchedLocation;
        final authState = authBloc.state;

        if (authState is AuthLoading) {
          return loc == splash ? null : splash;
        }
        if (authState is AuthUnauthenticated || authState is AuthError) {
          return loc == login ? null : login;
        }
        if (authState is AuthAuthenticated) {
          if (loc == splash || loc == login) {
            return authState.user.isAdmin ? adminDashboard : cashierPos;
          }
          if (authState.user.isCashier && _isAdminOnlyRoute(loc)) return cashierPos;
        }
        return null;
      },
      routes: [
        GoRoute(path: splash, pageBuilder: (_, s) => _page(s, const SplashScreen())),
        GoRoute(path: login, pageBuilder: (_, s) => _page(s, const LoginScreen())),
        GoRoute(path: adminDashboard, pageBuilder: (_, s) => _page(s, const AdminDashboardScreen())),
        GoRoute(
          path: products,
          pageBuilder: (_, s) => _page(s, const ProductListScreen()),
          routes: [
            GoRoute(path: 'add', pageBuilder: (_, s) => _page(s, const AddEditProductScreen())),
            GoRoute(
              path: ':id',
              pageBuilder: (_, s) => _page(s, ProductDetailsScreen(productId: s.pathParameters['id']!)),
              routes: [
                GoRoute(
                  path: 'edit',
                  pageBuilder: (_, s) => _page(s, AddEditProductScreen(productId: s.pathParameters['id'])),
                ),
              ],
            ),
          ],
        ),
        GoRoute(path: inventory, pageBuilder: (_, s) => _page(s, const InventoryDashboardScreen())),
        GoRoute(path: stockMovement, pageBuilder: (_, s) => _page(s, const StockMovementScreen())),
        GoRoute(
          path: sales,
          pageBuilder: (_, s) => _page(s, const SalesListScreen()),
          routes: [
            GoRoute(
              path: ':id',
              pageBuilder: (_, s) => _page(s, SalesDetailScreen(saleId: s.pathParameters['id']!)),
            ),
          ],
        ),
        GoRoute(path: categories, pageBuilder: (_, s) => _page(s, const CategoryScreen())),
        GoRoute(path: adminSettings, pageBuilder: (_, s) => _page(s, const SettingsScreen())),
        GoRoute(path: userManagement, pageBuilder: (_, s) => _page(s, const UserManagementScreen())),
        GoRoute(path: cashierPos, pageBuilder: (_, s) => _page(s, const PosScreen())),
        GoRoute(path: cashierProfile, pageBuilder: (_, s) => _page(s, const CashierProfileScreen())),
        GoRoute(path: checkout, pageBuilder: (_, s) => _page(s, const CheckoutScreen())),
        GoRoute(path: payment, pageBuilder: (_, s) => _page(s, const PaymentScreen())),
        GoRoute(
          path: receipt,
          pageBuilder: (_, s) => _page(s, ReceiptScreen(order: s.extra as OrderModel)),
        ),
        GoRoute(
          path: cashierOrders,
          pageBuilder: (_, s) => _page(s, const OrderHistoryScreen()),
          routes: [
            GoRoute(
              path: ':id',
              pageBuilder: (_, s) => _page(s, OrderDetailScreen(orderId: s.pathParameters['id']!)),
            ),
          ],
        ),
      ],
    );
  }

  static bool _isAdminOnlyRoute(String loc) {
    return loc.startsWith(adminDashboard) ||
        loc.startsWith(products) ||
        loc.startsWith(inventory) ||
        loc.startsWith(sales) ||
        loc.startsWith(categories) ||
        loc.startsWith(adminSettings) ||
        loc.startsWith(userManagement);
  }

  static void navigateTab(BuildContext context, int index) {
    switch (index) {
      case 0: context.go(adminDashboard);
      case 1: context.go(products);
      case 2: context.go(inventory);
      case 3: context.go(sales);
      case 4: context.go(adminSettings);
    }
  }

  static Page<void> _page(GoRouterState state, Widget child) {
    return CustomTransitionPage<void>(
      key: state.pageKey,
      child: child,
      transitionDuration: const Duration(milliseconds: 270),
      reverseTransitionDuration: const Duration(milliseconds: 200),
      transitionsBuilder: (context, animation, _, child) {
        return FadeTransition(
          opacity: CurvedAnimation(parent: animation, curve: Curves.easeOut),
          child: SlideTransition(
            position: Tween(begin: const Offset(0, 0.035), end: Offset.zero).animate(
              CurvedAnimation(parent: animation, curve: Curves.easeOutCubic),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

class _RouterRefreshStream extends ChangeNotifier {
  _RouterRefreshStream(Stream<dynamic> stream) {
    notifyListeners();
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }
  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}

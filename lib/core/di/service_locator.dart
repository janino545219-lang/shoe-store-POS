import '../../features/auth/data/repositories/auth_repository_impl.dart';
import '../../features/auth/data/sources/auth_remote_data_source.dart';
import '../../features/auth/domain/repositories/auth_repository.dart';
import '../../features/auth/presentation/bloc/auth_bloc.dart';

import '../../features/products/data/repositories/product_repository_impl.dart';
import '../../features/products/data/sources/product_remote_data_source.dart';
import '../../features/products/domain/repositories/product_repository.dart';
import '../../features/products/presentation/bloc/product_bloc.dart';

import '../../features/inventory/data/repositories/inventory_repository_impl.dart';
import '../../features/inventory/data/sources/inventory_remote_data_source.dart';
import '../../features/inventory/domain/repositories/inventory_repository.dart';
import '../../features/inventory/presentation/bloc/inventory_bloc.dart';

import '../../features/sales/data/repositories/sale_repository_impl.dart';
import '../../features/sales/data/sources/sale_remote_data_source.dart';
import '../../features/sales/domain/repositories/sale_repository.dart';
import '../../features/sales/presentation/bloc/sales_bloc.dart';

import '../../features/pos/presentation/bloc/cart_bloc.dart';

import '../../features/dashboard/data/sources/dashboard_remote_data_source.dart';
import '../../features/dashboard/presentation/bloc/dashboard_bloc.dart';

import '../../features/users/data/repositories/user_repository_impl.dart';
import '../../features/users/data/sources/user_remote_data_source.dart';
import '../../features/users/domain/repositories/user_repository.dart';
import '../../features/users/presentation/bloc/user_bloc.dart';

class ServiceLocator {
  ServiceLocator._();

  // ── Data sources (all use Firebase.instance internally) ───────────────────
  static final _authSource = AuthRemoteDataSource();
  static final _productSource = ProductRemoteDataSource();
  static final _inventorySource = InventoryRemoteDataSource();
  static final _saleSource = SaleRemoteDataSource();
  static final _dashboardSource = DashboardRemoteDataSource();
  static final _userSource = UserRemoteDataSource();

  // ── Repositories ───────────────────────────────────────────────────────────
  static final AuthRepository authRepo = AuthRepositoryImpl(_authSource);
  static final ProductRepository productRepo = ProductRepositoryImpl(_productSource);
  static final InventoryRepository inventoryRepo = InventoryRepositoryImpl(_inventorySource);
  static final SaleRepository saleRepo = SaleRepositoryImpl(_saleSource);
  static final UserRepository userRepo = UserRepositoryImpl(_userSource);

  // ── BLoC factories (new instance per call — blocs close with their widget) ─
  static AuthBloc createAuthBloc() => AuthBloc(authRepo);
  static ProductBloc createProductBloc() => ProductBloc(productRepo);
  static InventoryBloc createInventoryBloc() => InventoryBloc(inventoryRepo);
  static SalesBloc createSalesBloc() => SalesBloc(saleRepo);
  static CartBloc createCartBloc() => CartBloc(saleRepo);
  static DashboardBloc createDashboardBloc() => DashboardBloc(_dashboardSource);
  static UserBloc createUserBloc() => UserBloc(userRepo);
}

import '../../domain/entities/dashboard_stats.dart';
import '../../domain/repositories/dashboard_repository.dart';
import '../sources/dashboard_remote_data_source.dart';

class DashboardRepositoryImpl implements DashboardRepository {
  final DashboardRemoteDataSource _source;
  DashboardRepositoryImpl(this._source);

  @override
  Stream<DashboardStats> watchStats() => _source.watchStats();
}

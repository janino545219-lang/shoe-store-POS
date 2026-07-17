import 'package:equatable/equatable.dart';
import '../../domain/entities/dashboard_stats.dart';

abstract class DashboardEvent extends Equatable {
  const DashboardEvent();
  @override
  List<Object?> get props => [];
}

class WatchDashboard extends DashboardEvent {
  const WatchDashboard();
}

class DashboardStatsUpdated extends DashboardEvent {
  final DashboardStats stats;
  const DashboardStatsUpdated(this.stats);
  @override
  List<Object?> get props => [stats];
}

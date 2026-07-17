import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../data/sources/dashboard_remote_data_source.dart';
import '../../domain/entities/dashboard_stats.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

export 'dashboard_event.dart';
export 'dashboard_state.dart';

class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  final DashboardRemoteDataSource _source;
  StreamSubscription<DashboardStats>? _statsSub;

  DashboardBloc(this._source) : super(const DashboardInitial()) {
    on<WatchDashboard>(_onWatch);
    on<DashboardStatsUpdated>(_onUpdated);
  }

  Future<void> _onWatch(WatchDashboard event, Emitter<DashboardState> emit) async {
    emit(const DashboardLoading());
    await _statsSub?.cancel();
    _statsSub = _source.watchStats().listen(
      (stats) => add(DashboardStatsUpdated(stats)),
      onError: (e) => emit(DashboardError(e.toString())),
    );
  }

  void _onUpdated(DashboardStatsUpdated event, Emitter<DashboardState> emit) {
    emit(DashboardLoaded(event.stats));
  }

  @override
  Future<void> close() {
    _statsSub?.cancel();
    return super.close();
  }
}

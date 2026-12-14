import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/dashboard_repository.dart';
import 'status_stats_event.dart';
import 'status_stats_state.dart';

/// Loads status statistics in response to status-statistics events.
class StatusStatsBloc extends Bloc<StatusStatsEvent, StatusStatsState> {
  StatusStatsBloc(this._repository) : super(const StatusStatsInitial()) {
    on<StatusStatsRequested>(_onStatusStatsRequested);
  }

  final DashboardRepository _repository;

  Future<void> _onStatusStatsRequested(
    StatusStatsRequested event,
    Emitter<StatusStatsState> emit,
  ) async {
    emit(const StatusStatsLoading());
    try {
      final stats = await _repository.getStatusStats();
      emit(StatusStatsLoaded(stats));
    } on DashboardException catch (error) {
      emit(StatusStatsFailure(error.message));
    }
  }
}

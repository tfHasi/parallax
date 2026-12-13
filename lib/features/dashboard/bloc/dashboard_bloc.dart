import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/dashboard_repository.dart';
import 'dashboard_event.dart';
import 'dashboard_state.dart';

/// Loads dashboard data in response to dashboard events.
class DashboardBloc extends Bloc<DashboardEvent, DashboardState> {
  DashboardBloc(this._repository) : super(const DashboardInitial()) {
    on<DashboardRequested>(_onDashboardRequested);
  }

  final DashboardRepository _repository;

  Future<void> _onDashboardRequested(
    DashboardRequested event,
    Emitter<DashboardState> emit,
  ) async {
    emit(const DashboardLoading());
    try {
      final data = await _repository.getDashboard();
      emit(DashboardLoaded(data));
    } on DashboardException catch (error) {
      emit(DashboardFailure(error.message));
    }
  }
}

import '../data/dashboard_model.dart';

/// Base type for dashboard loading states.
abstract class DashboardState {
  const DashboardState();
}

/// Indicates that the dashboard has not started loading yet.
class DashboardInitial extends DashboardState {
  const DashboardInitial();
}

/// Indicates that dashboard data is being requested.
class DashboardLoading extends DashboardState {
  const DashboardLoading();
}

/// Contains dashboard data after a successful request.
class DashboardLoaded extends DashboardState {
  const DashboardLoaded(this.data);

  final DashboardData data;
}

/// Contains a user-friendly message after a failed request.
class DashboardFailure extends DashboardState {
  const DashboardFailure(this.message);

  final String message;
}

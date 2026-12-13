/// Base type for dashboard actions handled by the BLoC.
abstract class DashboardEvent {
  const DashboardEvent();
}

/// Requests the latest dashboard statistics.
class DashboardRequested extends DashboardEvent {
  const DashboardRequested();
}

/// Base event for status-statistics requests.
abstract class StatusStatsEvent {
  const StatusStatsEvent();
}

/// Requests the latest status statistics.
class StatusStatsRequested extends StatusStatsEvent {
  const StatusStatsRequested();
}

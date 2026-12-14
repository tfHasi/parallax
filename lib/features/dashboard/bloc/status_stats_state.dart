import '../data/status_stat_model.dart';

/// Base state for status-statistics loading.
abstract class StatusStatsState {
  const StatusStatsState();
}

/// Indicates that the status-statistics request has not started.
class StatusStatsInitial extends StatusStatsState {
  const StatusStatsInitial();
}

/// Indicates that status statistics are being requested.
class StatusStatsLoading extends StatusStatsState {
  const StatusStatsLoading();
}

/// Contains status statistics returned by the backend.
class StatusStatsLoaded extends StatusStatsState {
  const StatusStatsLoaded(this.stats);

  final List<StatusStat> stats;
}

/// Contains a user-friendly message after a failed request.
class StatusStatsFailure extends StatusStatsState {
  const StatusStatsFailure(this.message);

  final String message;
}

/// Base type for order-summary loading states.
abstract class OrdersSummaryState {
  const OrdersSummaryState();
}

/// Indicates that the order summary has not loaded yet.
class OrdersSummaryInitial extends OrdersSummaryState {
  const OrdersSummaryInitial();
}

/// Indicates that the order summary is being fetched.
class OrdersSummaryLoading extends OrdersSummaryState {
  const OrdersSummaryLoading();
}

/// Holds order counts after a successful summary request.
class OrdersSummaryLoaded extends OrdersSummaryState {
  const OrdersSummaryLoaded(this.counts);

  final Map<String, int> counts;
}

/// Holds a friendly message after a failed summary request.
class OrdersSummaryFailure extends OrdersSummaryState {
  const OrdersSummaryFailure(this.message);

  final String message;
}

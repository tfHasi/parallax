/// Base type for actions handled by the order-summary BLoC.
abstract class OrdersSummaryEvent {
  const OrdersSummaryEvent();
}

/// Requests the current counts for each order type.
class OrdersSummaryRequested extends OrdersSummaryEvent {
  const OrdersSummaryRequested();
}

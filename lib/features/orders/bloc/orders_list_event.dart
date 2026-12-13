/// Base type for actions handled by the order-list BLoC.
abstract class OrdersListEvent {
  const OrdersListEvent();
}

/// Requests orders and selects the status to show in the list.
class OrdersRequested extends OrdersListEvent {
  const OrdersRequested(this.statusKey);

  final String statusKey;
}

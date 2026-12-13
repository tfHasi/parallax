import '../data/order_model.dart';

/// Base type for order-list loading states.
abstract class OrdersListState {
  const OrdersListState();
}

/// Indicates that the order list has not loaded yet.
class OrdersListInitial extends OrdersListState {
  const OrdersListInitial();
}

/// Indicates that orders are being fetched.
class OrdersListLoading extends OrdersListState {
  const OrdersListLoading();
}

/// Holds the filtered orders after a successful request.
class OrdersListLoaded extends OrdersListState {
  const OrdersListLoaded({required this.orders, required this.statusKey});

  final List<Order> orders;
  final String statusKey;
}

/// Holds a friendly message after a failed order request.
class OrdersListFailure extends OrdersListState {
  const OrdersListFailure(this.message);

  final String message;
}

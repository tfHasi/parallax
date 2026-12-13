import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/orders_repository.dart';
import 'orders_list_event.dart';
import 'orders_list_state.dart';

/// Loads all orders and filters them for the selected status.
class OrdersListBloc extends Bloc<OrdersListEvent, OrdersListState> {
  OrdersListBloc(this._repository) : super(const OrdersListInitial()) {
    on<OrdersRequested>(_onOrdersRequested);
  }

  final OrdersRepository _repository;

  Future<void> _onOrdersRequested(
    OrdersRequested event,
    Emitter<OrdersListState> emit,
  ) async {
    emit(const OrdersListLoading());
    try {
      final allOrders = await _repository.getOrders();
      final orders = event.statusKey == 'all'
          ? allOrders
          : allOrders
                .where(
                  (order) => _normalizeStatus(order.status) == event.statusKey,
                )
                .toList();
      emit(OrdersListLoaded(orders: orders, statusKey: event.statusKey));
    } on OrdersException catch (error) {
      emit(OrdersListFailure(error.message));
    }
  }

  String _normalizeStatus(String status) {
    return status.trim().toLowerCase().replaceAll(RegExp(r'[ -]+'), '_');
  }
}

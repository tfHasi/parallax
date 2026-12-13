import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/orders_repository.dart';
import 'orders_summary_event.dart';
import 'orders_summary_state.dart';

/// Loads the count summary used by the My Orders grid.
class OrdersSummaryBloc extends Bloc<OrdersSummaryEvent, OrdersSummaryState> {
  OrdersSummaryBloc(this._repository) : super(const OrdersSummaryInitial()) {
    on<OrdersSummaryRequested>(_onOrdersSummaryRequested);
  }

  final OrdersRepository _repository;

  Future<void> _onOrdersSummaryRequested(
    OrdersSummaryRequested event,
    Emitter<OrdersSummaryState> emit,
  ) async {
    emit(const OrdersSummaryLoading());
    try {
      final counts = await _repository.getSummary();
      emit(OrdersSummaryLoaded(counts));
    } on OrdersException catch (error) {
      emit(OrdersSummaryFailure(error.message));
    }
  }
}

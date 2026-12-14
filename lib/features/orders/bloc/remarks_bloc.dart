import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/orders_repository.dart';
import 'remarks_event.dart';
import 'remarks_state.dart';

/// Adds remarks to orders.
class RemarksBloc extends Bloc<RemarksEvent, RemarksState> {
  RemarksBloc(this._repository) : super(const RemarkInitial()) {
    on<AddRemarkRequested>(_onAddRemarkRequested);
  }

  final OrdersRepository _repository;

  Future<void> _onAddRemarkRequested(
    AddRemarkRequested event,
    Emitter<RemarksState> emit,
  ) async {
    if (event.text.trim().isEmpty) return;

    emit(const RemarkAdding());
    try {
      final remark = await _repository.addRemark(event.orderId, event.text);
      emit(RemarkAdded(remark));
    } on OrdersException catch (error) {
      emit(RemarkFailure(error.message));
    }
  }
}

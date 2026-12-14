import 'package:flutter_bloc/flutter_bloc.dart';

import '../data/export_service.dart';
import '../data/order_model.dart';

/// Coordinates the order export request and its UI state.
class ExportCubit extends Cubit<ExportState> {
  ExportCubit(this._exportService) : super(const ExportInitial());

  final ExportService _exportService;

  Future<void> exportOrders(List<Order> orders, String status) async {
    emit(const ExportLoading());
    try {
      final result = await _exportService.exportOrders(orders, status);
      emit(ExportSuccess(result));
    } on ExportException catch (error) {
      emit(ExportFailure(error.message));
    }
  }
}

/// Base type for export states.
abstract class ExportState {
  const ExportState();
}

/// Indicates that no export has started.
class ExportInitial extends ExportState {
  const ExportInitial();
}

/// Indicates that an export is in progress.
class ExportLoading extends ExportState {
  const ExportLoading();
}

/// Holds the result of a successful export.
class ExportSuccess extends ExportState {
  const ExportSuccess(this.result);

  final ExportResult result;
}

/// Holds a friendly message after a failed export.
class ExportFailure extends ExportState {
  const ExportFailure(this.message);

  final String message;
}

import '../data/order_model.dart';

/// Base type for remark request states.
abstract class RemarksState {
  const RemarksState();
}

/// Indicates that no remark request has started.
class RemarkInitial extends RemarksState {
  const RemarkInitial();
}

/// Indicates that a remark is being added.
class RemarkAdding extends RemarksState {
  const RemarkAdding();
}

/// Holds the remark returned after a successful request.
class RemarkAdded extends RemarksState {
  const RemarkAdded(this.remark);

  final Remark remark;
}

/// Holds a friendly message after a failed remark request.
class RemarkFailure extends RemarksState {
  const RemarkFailure(this.message);

  final String message;
}

/// Base type for remark actions.
abstract class RemarksEvent {
  const RemarksEvent();
}

/// Requests adding a remark to an order.
class AddRemarkRequested extends RemarksEvent {
  const AddRemarkRequested(this.orderId, this.text);

  final String orderId;
  final String text;
}

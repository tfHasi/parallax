/// Represents one order status and its associated statistics.
class StatusStat {
  const StatusStat({
    required this.status,
    required this.orders,
    required this.deliveryCharge,
    required this.ratio,
  });

  final String status;
  final int orders;
  final num deliveryCharge;
  final int ratio;

  factory StatusStat.fromJson(Map<String, dynamic> json) {
    return StatusStat(
      status: json['status']?.toString() ?? '',
      orders: _asInt(json['orders']),
      deliveryCharge: _asNum(json['deliveryCharge']),
      ratio: _asInt(json['ratio']),
    );
  }
}

int _asInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

num _asNum(Object? value) {
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}

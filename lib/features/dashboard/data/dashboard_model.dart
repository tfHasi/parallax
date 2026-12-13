/// Holds the dashboard response and its three groups of statistics.
class DashboardData {
  const DashboardData({
    required this.orders,
    required this.finance,
    required this.statuses,
  });

  final OrderStatistics orders;
  final FinanceStatistics finance;
  final StatusStatistics statuses;

  factory DashboardData.fromJson(Map<String, dynamic> json) {
    return DashboardData(
      orders: OrderStatistics.fromJson(_asJsonObject(json['orders'])),
      finance: FinanceStatistics.fromJson(_asJsonObject(json['finance'])),
      statuses: StatusStatistics.fromJson(_asJsonObject(json['statuses'])),
    );
  }
}

/// Holds order count and delivery-charge totals.
class OrderStatistics {
  const OrderStatistics({
    required this.count,
    required this.totalDeliveryCharge,
  });

  final int count;
  final double totalDeliveryCharge;

  factory OrderStatistics.fromJson(Map<String, dynamic> json) {
    return OrderStatistics(
      count: _asInt(json['count']),
      totalDeliveryCharge: _asDouble(json['totalDeliveryCharge']),
    );
  }
}

/// Holds invoice totals used by the dashboard summary.
class FinanceStatistics {
  const FinanceStatistics({
    required this.invoiceValue,
    required this.pendingInvoice,
    required this.paidInvoiceValue,
    required this.approvedInvoice,
  });

  final double invoiceValue;
  final double pendingInvoice;
  final double paidInvoiceValue;
  final double approvedInvoice;

  factory FinanceStatistics.fromJson(Map<String, dynamic> json) {
    return FinanceStatistics(
      invoiceValue: _asDouble(json['invoiceValue']),
      pendingInvoice: _asDouble(json['pendingInvoice']),
      paidInvoiceValue: _asDouble(json['paidInvoiceValue']),
      approvedInvoice: _asDouble(json['approvedInvoice']),
    );
  }
}

/// Holds counts for each supported order status.
class StatusStatistics {
  const StatusStatistics({
    required this.pending,
    required this.processing,
    required this.shipped,
    required this.delivered,
    required this.returned,
  });

  final int pending;
  final int processing;
  final int shipped;
  final int delivered;
  final int returned;

  factory StatusStatistics.fromJson(Map<String, dynamic> json) {
    return StatusStatistics(
      pending: _asInt(json['pending']),
      processing: _asInt(json['processing']),
      shipped: _asInt(json['shipped']),
      delivered: _asInt(json['delivered']),
      returned: _asInt(json['returned']),
    );
  }
}

Map<String, dynamic> _asJsonObject(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map<String, dynamic>(
      (key, value) => MapEntry(key.toString(), value),
    );
  }
  return const {};
}

int _asInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

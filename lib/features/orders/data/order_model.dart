/// Represents one order and the details displayed in the order dialog.
class Order {
  const Order({
    required this.id,
    required this.status,
    required this.cod,
    required this.weight,
    required this.createdOn,
    required this.merchant,
    required this.customer,
    required this.history,
    required this.invoices,
    required this.remarks,
  });

  final String id;
  final String status;
  final num cod;
  final String weight;
  final String createdOn;
  final Merchant merchant;
  final Customer customer;
  final List<HistoryItem> history;
  final List<InvoiceItem> invoices;
  final List<Remark> remarks;

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: _asText(json['id']),
      status: _asText(json['status']),
      cod: _asNum(json['cod']),
      weight: _asText(json['weight']),
      createdOn: _asText(json['createdOn']),
      merchant: Merchant.fromJson(_asJsonMap(json['merchant'])),
      customer: Customer.fromJson(_asJsonMap(json['customer'])),
      history: _parseList(json['history'], HistoryItem.fromJson),
      invoices: _parseList(json['invoices'], InvoiceItem.fromJson),
      remarks: _parseList(json['remarks'], Remark.fromJson),
    );
  }
}

/// Holds merchant details used by the order summary.
class Merchant {
  const Merchant({
    this.name = '',
    this.code = '',
    this.pickupAddress = '',
    this.originCity = '',
    this.originWarehouse = '',
  });

  final String name;
  final String code;
  final String pickupAddress;
  final String originCity;
  final String originWarehouse;

  factory Merchant.fromJson(Map<String, dynamic> json) {
    return Merchant(
      name: _asText(json['name']),
      code: _asText(json['code']),
      pickupAddress: _asText(json['pickupAddress']),
      originCity: _asText(json['originCity']),
      originWarehouse: _asText(json['originWarehouse']),
    );
  }
}

/// Holds customer identity and destination details.
class Customer {
  const Customer({
    this.name = '',
    this.city = '',
    this.email = '',
    this.phone = '',
    this.destinationCity = '',
    this.destinationWarehouse = '',
  });

  final String name;
  final String city;
  final String email;
  final String phone;
  final String destinationCity;
  final String destinationWarehouse;

  factory Customer.fromJson(Map<String, dynamic> json) {
    return Customer(
      name: _asText(json['name']),
      city: _asText(json['city']),
      email: _asText(json['email']),
      phone: _asText(json['phone']),
      destinationCity: _asText(json['destinationCity']),
      destinationWarehouse: _asText(json['destinationWarehouse']),
    );
  }
}

/// Holds one order-history timeline entry.
class HistoryItem {
  const HistoryItem({
    this.status = '',
    this.description = '',
    this.userName = '',
    this.userRole = '',
  });

  final String status;
  final String description;
  final String userName;
  final String userRole;

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      status: _asText(json['status']),
      description: _asText(json['description']),
      userName: _asText(json['userName']),
      userRole: _asText(json['userRole']),
    );
  }
}

/// Holds one invoice-history timeline entry.
class InvoiceItem {
  const InvoiceItem({
    this.status = '',
    this.amount = 0,
    this.userName = '',
    this.userRole = '',
  });

  final String status;
  final num amount;
  final String userName;
  final String userRole;

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      status: _asText(json['status']),
      amount: _asNum(json['amount']),
      userName: _asText(json['userName']),
      userRole: _asText(json['userRole']),
    );
  }
}

/// Holds one order remark and its read status.
class Remark {
  const Remark({
    this.remarkedBy = '',
    this.remark = '',
    this.tags = const [],
    this.date = '',
    this.readBy = 0,
  });

  final String remarkedBy;
  final String remark;
  final List<String> tags;
  final String date;
  final int readBy;

  factory Remark.fromJson(Map<String, dynamic> json) {
    final rawTags = json['tags'];
    return Remark(
      remarkedBy: _asText(json['remarkedBy']),
      remark: _asText(json['remark']),
      tags: rawTags is List ? rawTags.map(_asText).toList() : const [],
      date: _asText(json['date']),
      readBy: _asInt(json['readBy']),
    );
  }
}

Map<String, dynamic> _asJsonMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map<String, dynamic>(
      (key, value) => MapEntry(key.toString(), value),
    );
  }
  return const {};
}

List<T> _parseList<T>(Object? value, T Function(Map<String, dynamic>) parse) {
  if (value is! List) return const [];
  return value.whereType<Map>().map((item) => parse(_asJsonMap(item))).toList();
}

String _asText(Object? value) => value?.toString() ?? '';

num _asNum(Object? value) {
  if (value is num) return value;
  return num.tryParse(value?.toString() ?? '') ?? 0;
}

int _asInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

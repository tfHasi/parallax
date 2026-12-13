/// Represents one order and the details shown across the order screens.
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
  final double cod;
  final String weight;
  final String createdOn;
  final Party merchant;
  final Party customer;
  final List<HistoryItem> history;
  final List<InvoiceItem> invoices;
  final List<Remark> remarks;

  factory Order.fromJson(Map<String, dynamic> json) {
    return Order(
      id: _asText(json['id']),
      status: _asText(json['status']),
      cod: _asDouble(json['cod']),
      weight: _asText(json['weight']),
      createdOn: _asText(json['createdOn']),
      merchant: Party.fromJson(_asJsonMap(json['merchant'])),
      customer: Party.fromJson(_asJsonMap(json['customer'])),
      history: _parseList(json['history'], HistoryItem.fromJson),
      invoices: _parseList(json['invoices'], InvoiceItem.fromJson),
      remarks: _parseList(json['remarks'], Remark.fromJson),
    );
  }
}

/// Holds merchant or customer contact details for an order.
class Party {
  const Party({required this.name, required this.phone, required this.address});

  final String name;
  final String phone;
  final String address;

  factory Party.fromJson(Map<String, dynamic> json) {
    return Party(
      name: _asText(json['name']),
      phone: _asText(json['phone']),
      address: _asText(json['address']),
    );
  }
}

/// Holds one order-history title and date.
class HistoryItem {
  const HistoryItem({required this.title, required this.date});

  final String title;
  final String date;

  factory HistoryItem.fromJson(Map<String, dynamic> json) {
    return HistoryItem(
      title: _asText(json['title']),
      date: _asText(json['date']),
    );
  }
}

/// Holds one invoice-history entry.
class InvoiceItem {
  const InvoiceItem({
    required this.title,
    required this.date,
    required this.amount,
  });

  final String title;
  final String date;
  final double amount;

  factory InvoiceItem.fromJson(Map<String, dynamic> json) {
    return InvoiceItem(
      title: _asText(json['title']),
      date: _asText(json['date']),
      amount: _asDouble(json['amount']),
    );
  }
}

/// Holds one read-only order remark and its date.
class Remark {
  const Remark({required this.text, required this.date});

  final String text;
  final String date;

  factory Remark.fromJson(Map<String, dynamic> json) {
    return Remark(text: _asText(json['text']), date: _asText(json['date']));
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

double _asDouble(Object? value) {
  if (value is num) return value.toDouble();
  return double.tryParse(value?.toString() ?? '') ?? 0;
}

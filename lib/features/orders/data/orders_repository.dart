import 'dart:convert';

import 'package:dio/dio.dart';

import 'order_model.dart';

/// Retrieves order summaries and order records from the backend.
class OrdersRepository {
  OrdersRepository(this._dio);

  static const String _loadErrorMessage =
      'Could not load orders. Please check your connection and try again.';
  static const String _addRemarkErrorMessage =
      'Could not add the remark. Please try again.';
  static const String _remarkAuthor = 'TestMerchant';
  static const List<String> _summaryKeys = [
    'all',
    'draft',
    'confirmed',
    'cancelled',
    'delivered',
    'partially_delivered',
    'rescheduled',
    'failed_to_deliver',
  ];

  final Dio _dio;

  Future<Map<String, int>> getSummary() async {
    try {
      final response = await _dio.get('/orders/summary');
      final data = _asJsonMap(_decodeResponse(response.data));
      if (data == null) throw const OrdersException(_loadErrorMessage);

      return {for (final key in _summaryKeys) key: _asInt(data[key])};
    } on DioException catch (_) {
      throw const OrdersException(_loadErrorMessage);
    } on FormatException catch (_) {
      throw const OrdersException(_loadErrorMessage);
    }
  }

  Future<List<Order>> getOrders() async {
    try {
      final response = await _dio.get('/orders');
      final data = _decodeResponse(response.data);
      if (data is! List) throw const OrdersException(_loadErrorMessage);

      return data
          .whereType<Map>()
          .map((item) => Order.fromJson(_asJsonMap(item)!))
          .toList();
    } on DioException catch (_) {
      throw const OrdersException(_loadErrorMessage);
    } on FormatException catch (_) {
      throw const OrdersException(_loadErrorMessage);
    }
  }

  Future<Remark> addRemark(String orderId, String text) async {
    try {
      final submittedAt = DateTime.now().toUtc().toIso8601String();
      final response = await _dio.post(
        '/orders/$orderId/remarks',
        data: {
          'remark': text,
          'remarkedBy': _remarkAuthor,
          'date': submittedAt,
        },
      );
      final data = _asJsonMap(_decodeResponse(response.data));
      if (data == null) {
        throw const OrdersException(_addRemarkErrorMessage);
      }

      final normalizedData = Map<String, dynamic>.of(data);
      normalizedData['remarkedBy'] = _remarkAuthor;
      if (_asText(normalizedData['remark']).isEmpty &&
          _asText(normalizedData['text']).isNotEmpty) {
        normalizedData['remark'] = normalizedData['text'];
      }
      if (!_hasTime(_asText(normalizedData['date']))) {
        normalizedData['date'] = submittedAt;
      }

      return Remark.fromJson(normalizedData);
    } on DioException catch (_) {
      throw const OrdersException(_addRemarkErrorMessage);
    } on FormatException catch (_) {
      throw const OrdersException(_addRemarkErrorMessage);
    }
  }
}

/// Represents a request failure with a message suitable for the UI.
class OrdersException implements Exception {
  const OrdersException(this.message);

  final String message;
}

Object? _decodeResponse(Object? responseData) {
  if (responseData is String) return jsonDecode(responseData);
  return responseData;
}

Map<String, dynamic>? _asJsonMap(Object? value) {
  if (value is Map<String, dynamic>) return value;
  if (value is Map) {
    return value.map<String, dynamic>(
      (key, value) => MapEntry(key.toString(), value),
    );
  }
  return null;
}

int _asInt(Object? value) {
  if (value is num) return value.toInt();
  return int.tryParse(value?.toString() ?? '') ?? 0;
}

String _asText(Object? value) => value?.toString() ?? '';

bool _hasTime(String value) => RegExp(r'\d{1,2}:\d{2}').hasMatch(value);

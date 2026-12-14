import 'dart:convert';

import 'package:dio/dio.dart';

import 'dashboard_model.dart';
import 'status_stat_model.dart';

/// Fetches dashboard statistics from the backend.
class DashboardRepository {
  DashboardRepository(this._dio);

  static const String _loadErrorMessage =
      'Could not load dashboard data. Please check your connection and try again.';
  static const String _loadStatusErrorMessage =
      'Could not load status statistics. Please check your connection and try again.';

  final Dio _dio;

  Future<DashboardData> getDashboard() async {
    try {
      final response = await _dio.get('/dashboard');
      var responseData = response.data;

      if (responseData is String) {
        try {
          responseData = jsonDecode(responseData);
        } on FormatException {
          throw const DashboardException(_loadErrorMessage);
        }
      }

      if (responseData is Map<String, dynamic>) {
        return DashboardData.fromJson(responseData);
      }
      if (responseData is Map) {
        final json = responseData.map<String, dynamic>(
          (key, value) => MapEntry(key.toString(), value),
        );
        return DashboardData.fromJson(json);
      }

      throw const DashboardException(_loadErrorMessage);
    } on DioException catch (_) {
      throw const DashboardException(_loadErrorMessage);
    }
  }

  Future<List<StatusStat>> getStatusStats() async {
    try {
      final response = await _dio.get('/status-statistics');
      var responseData = response.data;

      if (responseData is String) {
        responseData = jsonDecode(responseData);
      }

      if (responseData is! List) {
        throw const DashboardException(_loadStatusErrorMessage);
      }

      return responseData
          .whereType<Map>()
          .map(
            (item) => StatusStat.fromJson(
              item.map<String, dynamic>(
                (key, value) => MapEntry(key.toString(), value),
              ),
            ),
          )
          .toList();
    } on DioException catch (_) {
      throw const DashboardException(_loadStatusErrorMessage);
    } on FormatException catch (_) {
      throw const DashboardException(_loadStatusErrorMessage);
    }
  }
}

/// Represents a dashboard request failure safe to display in the UI.
class DashboardException implements Exception {
  const DashboardException(this.message);

  final String message;
}

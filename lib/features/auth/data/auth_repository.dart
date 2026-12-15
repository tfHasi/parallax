import 'package:dio/dio.dart';

import '../../../core/constants.dart';

/// Sends authentication requests and translates server failures for the UI.
class AuthRepository {
  AuthRepository([Dio? dio]) : _dio = dio ?? Dio(BaseOptions(baseUrl: baseUrl));

  static const String _invalidCredentialsMessage = 'Invalid email or password.';
  static const String _serverErrorMessage =
      'Something went wrong. Please try again later.';
  static const String _accountNotFoundMessage =
      'No account found for this email';
  static const String _forgotPasswordErrorMessage =
      'Could not send reset instructions. Try again.';
  static const String _forgotPasswordSuccessMessage =
      'Password reset instructions sent';
  final Dio _dio;

  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
        options: Options(
          headers: {
            'x-mock-match-request-body': 'true',
            'Content-Type': 'application/json',
          },
        ),
      );
      final data = response.data;

      if (data is Map && data['token'] is String) {
        final token = data['token'] as String;
        if (token.isNotEmpty) {
          return token;
        }
      }

      throw const AuthException(_serverErrorMessage);
    } on DioException catch (error) {
      if (error.response?.statusCode == 401 ||
          error.response?.statusCode == 404) {
        throw const AuthException(_invalidCredentialsMessage);
      }
      throw const AuthException(_serverErrorMessage);
    }
  }

  Future<String> forgotPassword(String email) async {
    try {
      final response = await _dio.post(
        '/forgot-password',
        data: {'email': email},
        options: Options(
          headers: {
            'x-mock-match-request-body': 'true',
            'Content-Type': 'application/json',
          },
        ),
      );
      final data = response.data;

      if (data is Map && data['message'] is String) {
        return data['message'] as String;
      }

      return _forgotPasswordSuccessMessage;
    } on DioException catch (error) {
      if (error.response?.statusCode == 404) {
        throw const AuthException(_accountNotFoundMessage);
      }
      throw const AuthException(_forgotPasswordErrorMessage);
    }
  }
}

/// Represents an authentication error with a message suitable for display.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}

import 'package:dio/dio.dart';

/// Sends authentication requests and translates server failures for the UI.
class AuthRepository {
  AuthRepository(this._dio);

  static const String _invalidCredentialsMessage = 'Invalid email or password.';
  static const String _serverErrorMessage =
      'Something went wrong. Please try again later.';

  final Dio _dio;

  Future<String> login({
    required String email,
    required String password,
  }) async {
    try {
      final response = await _dio.post(
        '/login',
        data: {'email': email, 'password': password},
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
      if (error.response?.statusCode == 401) {
        throw const AuthException(_invalidCredentialsMessage);
      }
      throw const AuthException(_serverErrorMessage);
    }
  }
}

/// Represents an authentication error with a message suitable for display.
class AuthException implements Exception {
  const AuthException(this.message);

  final String message;
}

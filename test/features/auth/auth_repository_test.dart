import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax/features/auth/data/auth_repository.dart';

class _MockDio extends Mock implements Dio {}

void main() {
  const email = 'merchant@test.com';
  const password = 'password123';

  test(
    'login passes entered credentials through and returns the server token',
    () async {
      final dio = _MockDio();
      when(
        () => dio.post<dynamic>(
          '/login',
          data: {'email': email, 'password': password},
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/login'),
          data: {'token': 'mock-token-abc123'},
        ),
      );

      final token = await AuthRepository(dio)
          .login(email: email, password: password);

      expect(token, 'mock-token-abc123');
      final options =
          verify(
                () => dio.post<dynamic>(
                  '/login',
                  data: {'email': email, 'password': password},
                  options: captureAny(named: 'options'),
                ),
              ).captured.single
              as Options;
      expect(options.headers?['x-mock-match-request-body'], 'true');
      expect(options.headers?['Content-Type'], 'application/json');
    },
  );

  test(
    'login maps a mock-server no-match response to invalid credentials',
    () async {
      final dio = _MockDio();
      const invalidEmail = 'other@example.com';
      const invalidPassword = 'wrong-password';
      when(
        () => dio.post<dynamic>(
          '/login',
          data: {'email': invalidEmail, 'password': invalidPassword},
          options: any(named: 'options'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/login'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/login'),
            statusCode: 404,
          ),
        ),
      );

      await expectLater(
        AuthRepository(dio)
            .login(email: invalidEmail, password: invalidPassword),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            'Invalid email or password.',
          ),
        ),
      );
      verify(
        () => dio.post<dynamic>(
          '/login',
          data: {'email': invalidEmail, 'password': invalidPassword},
          options: any(named: 'options'),
        ),
      ).called(1);
    },
  );
}

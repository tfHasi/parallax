import 'package:bloc_test/bloc_test.dart';
import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:mocktail/mocktail.dart';
import 'package:parallax/features/auth/bloc/forgot_password_cubit.dart';
import 'package:parallax/features/auth/data/auth_repository.dart';
import 'package:parallax/features/auth/presentation/forgot_password_dialog.dart';

/// Mocks Dio for password-reset repository tests.
class _MockDio extends Mock implements Dio {}

/// Mocks the password-reset repository for cubit state tests.
class _MockAuthRepository extends Mock implements AuthRepository {}

void main() {
  const email = 'merchant@test.com';

  test(
    'forgotPassword posts the email and returns the response message',
    () async {
      final dio = _MockDio();
      when(
        () => dio.post<dynamic>(
          '/forgot-password',
          data: {'email': email},
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/forgot-password'),
          data: {'message': 'Check your email'},
        ),
      );

      final message = await AuthRepository(dio).forgotPassword(email);

      expect(message, 'Check your email');
      final options =
          verify(
                () => dio.post<dynamic>(
                  '/forgot-password',
                  data: {'email': email},
                  options: captureAny(named: 'options'),
                ),
              ).captured.single
              as Options;
      expect(options.headers?['x-mock-match-request-body'], 'true');
      expect(options.headers?['Content-Type'], 'application/json');
    },
  );

  test(
    'forgotPassword uses the default message when response has no message',
    () async {
      final dio = _MockDio();
      when(
        () => dio.post<dynamic>(
          '/forgot-password',
          data: {'email': email},
          options: any(named: 'options'),
        ),
      ).thenAnswer(
        (_) async => Response<dynamic>(
          requestOptions: RequestOptions(path: '/forgot-password'),
          data: <String, dynamic>{},
        ),
      );

      expect(
        await AuthRepository(dio).forgotPassword(email),
        'Password reset instructions sent',
      );
    },
  );

  test('forgotPassword forwards unknown emails to the mock server', () async {
    final dio = _MockDio();
    const unknownEmail = 'other@example.com';
    when(
      () => dio.post<dynamic>(
        '/forgot-password',
        data: {'email': unknownEmail},
        options: any(named: 'options'),
      ),
    ).thenThrow(
      DioException(
        requestOptions: RequestOptions(path: '/forgot-password'),
        response: Response<dynamic>(
          requestOptions: RequestOptions(path: '/forgot-password'),
          statusCode: 404,
        ),
      ),
    );

    await expectLater(
      AuthRepository(dio).forgotPassword(unknownEmail),
      throwsA(
        isA<AuthException>().having(
          (error) => error.message,
          'message',
          'No account found for this email',
        ),
      ),
    );
    verify(
      () => dio.post<dynamic>(
        '/forgot-password',
        data: {'email': unknownEmail},
        options: any(named: 'options'),
      ),
    ).called(1);
  });

  test(
    'forgotPassword maps other request failures to a friendly message',
    () async {
      final dio = _MockDio();
      when(
        () => dio.post<dynamic>(
          '/forgot-password',
          data: {'email': email},
          options: any(named: 'options'),
        ),
      ).thenThrow(
        DioException(
          requestOptions: RequestOptions(path: '/forgot-password'),
          response: Response<dynamic>(
            requestOptions: RequestOptions(path: '/forgot-password'),
            statusCode: 500,
          ),
        ),
      );

      expect(
        AuthRepository(dio).forgotPassword(email),
        throwsA(
          isA<AuthException>().having(
            (error) => error.message,
            'message',
            'Could not send reset instructions. Try again.',
          ),
        ),
      );
    },
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits loading and success when reset instructions are sent',
    build: () {
      final repository = _MockAuthRepository();
      when(() => repository.forgotPassword(email))
          .thenAnswer((_) async => 'Check your email');
      return ForgotPasswordCubit(repository);
    },
    act: (cubit) => cubit.submit(email),
    expect: () => [
      isA<ForgotPasswordLoading>(),
      isA<ForgotPasswordSuccess>().having(
        (state) => state.message,
        'message',
        'Check your email',
      ),
    ],
  );

  blocTest<ForgotPasswordCubit, ForgotPasswordState>(
    'emits loading and failure when the repository rejects the request',
    build: () {
      final repository = _MockAuthRepository();
      when(() => repository.forgotPassword(email))
          .thenThrow(const AuthException('No account found for this email'));
      return ForgotPasswordCubit(repository);
    },
    act: (cubit) => cubit.submit(email),
    expect: () => [
      isA<ForgotPasswordLoading>(),
      isA<ForgotPasswordFailure>().having(
        (state) => state.message,
        'message',
        'No account found for this email',
      ),
    ],
  );

  testWidgets('validates email inline before submitting', (tester) async {
    final repository = _MockAuthRepository();
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: Builder(
            builder: (context) => TextButton(
              onPressed: () => showDialog<void>(
                context: context,
                builder: (_) => BlocProvider(
                  create: (_) => ForgotPasswordCubit(repository),
                  child: const ForgotPasswordDialog(),
                ),
              ),
              child: const Text('Open'),
            ),
          ),
        ),
      ),
    );

    await tester.tap(find.text('Open'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter your email.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField), 'invalid-email');
    await tester.tap(find.text('Submit'));
    await tester.pumpAndSettle();
    expect(find.text('Enter a valid email address.'), findsOneWidget);
    verifyNever(() => repository.forgotPassword(any()));
  });
}

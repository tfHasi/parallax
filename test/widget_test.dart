import 'package:dio/dio.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:parallax/features/auth/bloc/auth_bloc.dart';
import 'package:parallax/features/auth/data/auth_repository.dart';
import 'package:parallax/features/auth/presentation/login_page.dart';

void main() {
  testWidgets('login form validates required fields', (tester) async {
    await tester.pumpWidget(
      BlocProvider(
        create: (_) => AuthBloc(AuthRepository(Dio())),
        child: const MaterialApp(home: LoginPage()),
      ),
    );

    expect(find.byType(TextFormField), findsNWidgets(2));
    await tester.ensureVisible(find.text('Log In'));
    await tester.tap(find.text('Log In'));
    await tester.pump();

    expect(find.text('Enter your email.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget);

    await tester.enterText(find.byType(TextFormField).first, 'not-an-email');
    await tester.tap(find.text('Log In'));
    await tester.pump();

    expect(find.text('Enter a valid email address.'), findsOneWidget);
  });
}

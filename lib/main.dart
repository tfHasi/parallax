import 'package:dio/dio.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/splash_page.dart';

void main() {
  runApp(const MyApp());
}

/// Creates the app and provides authentication dependencies to its pages.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) => AuthBloc(
        AuthRepository(
          Dio(
            BaseOptions(
              baseUrl: baseUrl,
              headers: {'x-mock-match-request-body': 'true'},
            ),
          ),
        ),
      ),
      child: MaterialApp(
        title: 'Parallax Orders',
        theme: ThemeData(useMaterial3: true),
        home: const SplashPage(),
      ),
    );
  }
}

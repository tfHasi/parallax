import 'package:dio/dio.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/constants.dart';
import 'core/theme/app_colors.dart';
import 'features/auth/bloc/auth_bloc.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/presentation/splash_page.dart';
import 'firebase_options.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  runApp(const MyApp());
}

/// Creates the app and provides authentication dependencies to its pages.
class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (_) =>
          AuthBloc(AuthRepository(Dio(BaseOptions(baseUrl: baseUrl)))),
      child: MaterialApp(
        title: 'Parallax Orders',
        theme: ThemeData(
          useMaterial3: true,
          primaryColor: AppColors.primaryDark,
          scaffoldBackgroundColor: AppColors.white,
          colorScheme:
              ColorScheme.fromSeed(
                seedColor: AppColors.primaryDark,
                brightness: Brightness.light,
              ).copyWith(
                primary: AppColors.primaryDark,
                onPrimary: AppColors.white,
                surface: AppColors.white,
              ),
          textTheme: GoogleFonts.interTextTheme(),
        ),
        home: const SplashPage(),
      ),
    );
  }
}

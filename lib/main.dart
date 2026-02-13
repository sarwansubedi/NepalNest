import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:nepalnest/Views/auth/bottonNav/main_nav_page.dart';

import 'firebase_options.dart';

// AUTH SCREENS
import 'package:nepalnest/Views/auth/login_page.dart';
import 'package:nepalnest/Views/auth/create_account_page.dart';
import 'package:nepalnest/Views/auth/forgot_password_page.dart';

// APP THEME
import 'package:nepalnest/theme/app_colors.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (Firebase.apps.isEmpty) {
    await Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    );
  }

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NepalNest',
      debugShowCheckedModeBanner: false,

      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,

        colorScheme: ColorScheme(
          brightness: Brightness.light,
          primary: AppColors.primaryRed,
          onPrimary: Colors.white,
          secondary: AppColors.accentGreen,
          onSecondary: Colors.white,
          error: Colors.red,
          onError: Colors.white,
          surface: Colors.white,
          onSurface: AppColors.textDark,
        ),

        appBarTheme: const AppBarTheme(
          backgroundColor: AppColors.primaryRed,
          foregroundColor: Colors.white,
          centerTitle: true,
          elevation: 0,
        ),

        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.textGray),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(
              color: AppColors.primaryRed,
              width: 1.5,
            ),
          ),
          hintStyle: const TextStyle(color: AppColors.textGray),
        ),
      ),

      // ROUTES
      routes: {
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const CreateAccountPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/home': (context) => MainNavigationPage(), // ✅ FIXED (NO const)
      },

      home: const LoginPage(),
    );
  }
}

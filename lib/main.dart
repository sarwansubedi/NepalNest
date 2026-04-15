import 'package:flutter/material.dart';
import 'package:nepalnest/Views/auth/bottonNav/main_nav_page.dart';

// AUTH SCREENS
import 'package:nepalnest/Views/auth/login_page.dart';
import 'package:nepalnest/Views/auth/create_account_page.dart';
import 'package:nepalnest/Views/auth/forgot_password_page.dart';


// APP THEME
import 'package:nepalnest/theme/app_colors.dart';

// AUTH SERVICE
import 'package:nepalnest/services/auth_service.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  Future<Widget> _getStartPage() async {
    final isLoggedIn = await AuthService.isLoggedIn();

    if (isLoggedIn) {
      return MainNavigationPage();
    } else {
      return const LoginPage();
    }
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'NepalNest',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        scaffoldBackgroundColor: AppColors.background,
        colorScheme: const ColorScheme(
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
          enabledBorder: OutlineInputBorder(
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
      routes: {
        '/login': (context) => const LoginPage(),
        '/signup': (context) => const CreateAccountPage(),
        '/forgot-password': (context) => const ForgotPasswordPage(),
        '/home': (context) => MainNavigationPage(),

        // Optional named routes
        '/verify-otp': (context) => const Scaffold(
              body: Center(
                child: Text('Open VerifyOtpPage using MaterialPageRoute'),
              ),
            ),
        '/reset-password': (context) => const Scaffold(
              body: Center(
                child: Text('Open ResetPasswordPage using MaterialPageRoute'),
              ),
            ),
      },
      home: FutureBuilder<Widget>(
        future: _getStartPage(),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Scaffold(
              backgroundColor: AppColors.background,
              body: Center(
                child: CircularProgressIndicator(
                  color: AppColors.primaryRed,
                ),
              ),
            );
          }

          if (snapshot.hasData) {
            return snapshot.data!;
          }

          return const LoginPage();
        },
      ),
    );
  }
}
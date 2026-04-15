import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class AuthService {
  static const String baseUrl =
      'https://nepalnest-backend.onrender.com/api';

  static Future<Map<String, dynamic>> signup({
    required String fullName,
    required String email,
    required String phone,
    required String address,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/signup/');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'full_name': fullName,
        'email': email,
        'phone': phone,
        'address': address,
        'password': password,
      }),
    );

    print("SIGNUP STATUS: ${response.statusCode}");
    print("SIGNUP BODY: ${response.body}");

    Map<String, dynamic> data = {};
    if (response.body.trim().startsWith("{")) {
      data = jsonDecode(response.body);
    }

    if (response.statusCode == 201) {
      return {
        'success': true,
        'message': data['message'] ?? 'Signup successful',
        'user': data['user'],
      };
    } else {
      return {
        'success': false,
        'message': data['error'] ??
            data['email']?.toString() ??
            data['password']?.toString() ??
            'Signup failed',
      };
    }
  }

  static Future<Map<String, dynamic>> verifyEmail({
    required String email,
    required String otp,
  }) async {
    final url = Uri.parse('$baseUrl/verify-email/');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'otp': otp,
      }),
    );

    print("VERIFY EMAIL STATUS: ${response.statusCode}");
    print("VERIFY EMAIL BODY: ${response.body}");

    Map<String, dynamic> data = {};
    if (response.body.trim().startsWith("{")) {
      data = jsonDecode(response.body);
    }

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': data['message'] ?? 'Email verified successfully',
      };
    } else {
      return {
        'success': false,
        'message': data['error'] ?? 'Email verification failed',
      };
    }
  }

  static Future<Map<String, dynamic>> resendVerificationOtp({
    required String email,
  }) async {
    final url = Uri.parse('$baseUrl/resend-verification-otp/');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
      }),
    );

    print("RESEND OTP STATUS: ${response.statusCode}");
    print("RESEND OTP BODY: ${response.body}");

    Map<String, dynamic> data = {};
    if (response.body.trim().startsWith("{")) {
      data = jsonDecode(response.body);
    }

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': data['message'] ?? 'OTP resent successfully',
      };
    } else {
      return {
        'success': false,
        'message': data['error'] ?? 'Failed to resend OTP',
      };
    }
  }

  static Future<Map<String, dynamic>> login({
    required String email,
    required String password,
  }) async {
    final url = Uri.parse('$baseUrl/login/');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password': password,
      }),
    );

    print("LOGIN STATUS: ${response.statusCode}");
    print("LOGIN BODY: ${response.body}");

    Map<String, dynamic> data = {};
    if (response.body.trim().startsWith("{")) {
      data = jsonDecode(response.body);
    }

    if (response.statusCode == 200) {
      final prefs = await SharedPreferences.getInstance();

      await prefs.setBool('is_logged_in', true);
      await prefs.setInt('user_id', data['user']['id']);
      await prefs.setString('full_name', data['user']['full_name'] ?? '');
      await prefs.setString('email', data['user']['email'] ?? '');
      await prefs.setString('phone', data['user']['phone'] ?? '');
      await prefs.setString('address', data['user']['address'] ?? '');
      await prefs.setBool(
        'email_verified',
        data['user']['email_verified'] ?? true,
      );

      return {
        'success': true,
        'message': data['message'] ?? 'Login successful',
        'user': data['user'],
      };
    } else if (response.statusCode == 403) {
      return {
        'success': false,
        'needs_verification': true,
        'message': data['error'] ?? 'Email not verified',
      };
    } else {
      return {
        'success': false,
        'message': data['error'] ?? 'Login failed',
      };
    }
  }

  static Future<Map<String, dynamic>> requestPasswordReset({
    required String email,
  }) async {
    final url = Uri.parse('$baseUrl/request-password-reset/');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
      }),
    );

    print("REQUEST RESET STATUS: ${response.statusCode}");
    print("REQUEST RESET BODY: ${response.body}");

    Map<String, dynamic> data = {};
    if (response.body.trim().startsWith("{")) {
      data = jsonDecode(response.body);
    }

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': data['message'] ?? 'Reset OTP sent successfully',
      };
    } else {
      return {
        'success': false,
        'message': data['error'] ?? 'Failed to send reset OTP',
      };
    }
  }

  static Future<Map<String, dynamic>> resetPassword({
    required String email,
    required String otp,
    required String newPassword,
  }) async {
    final url = Uri.parse('$baseUrl/reset-password/');

    final response = await http.post(
      url,
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'otp': otp,
        'new_password': newPassword,
      }),
    );

    print("RESET PASSWORD STATUS: ${response.statusCode}");
    print("RESET PASSWORD BODY: ${response.body}");

    Map<String, dynamic> data = {};
    if (response.body.trim().startsWith("{")) {
      data = jsonDecode(response.body);
    }

    if (response.statusCode == 200) {
      return {
        'success': true,
        'message': data['message'] ?? 'Password reset successful',
      };
    } else {
      return {
        'success': false,
        'message': data['error'] ?? 'Password reset failed',
      };
    }
  }

  static Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
  }

  static Future<bool> isLoggedIn() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getBool('is_logged_in') ?? false;
  }

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt('user_id');
  }

  static Future<String?> getEmail() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('email');
  }

  static Future<String?> getFullName() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('full_name');
  }
}
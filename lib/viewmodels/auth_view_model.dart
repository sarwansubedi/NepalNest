import '../services/auth_service.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;

class AuthViewModel {
  static const String baseUrl =
      "https://nepalnest-backend.onrender.com/api";

  // ================= SIGN UP =================
  Future<String> signup(
    String name,
    String email,
    String password,
    String phone,
    String address,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/signup/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "full_name": name.trim(),
          "email": email.trim(),
          "phone": phone.trim(),
          "address": address.trim(),
          "password": password.trim(),
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 201) {
        return data["message"] ?? "SignUp Successful";
      } else {
        if (data is Map) {
          if (data["email"] != null) {
            return data["email"][0].toString();
          }
          if (data["password"] != null) {
            return data["password"][0].toString();
          }
          if (data["full_name"] != null) {
            return data["full_name"][0].toString();
          }
          if (data["phone"] != null) {
            return data["phone"][0].toString();
          }
          if (data["address"] != null) {
            return data["address"][0].toString();
          }
          if (data["error"] != null) {
            return data["error"].toString();
          }
        }
        return "SignUp Failed";
      }
    } catch (e) {
      return "Server error: $e";
    }
  }

  // ================= LOGIN =================
  Future<String> login(String email, String password) async {
    final result = await AuthService.login(
      email: email.trim(),
      password: password.trim(),
    );

    if (result["success"] == true) {
      return "Login Successful";
    } else {
      return result["message"] ?? "Login Failed";
    }
  }

  // ================= FORGOT PASSWORD =================
  Future<String> resetPassword(String email) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/forgot-password/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "email": email.trim(),
          "new_password": "12345678",
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data["message"] ?? "Password reset successful";
      } else {
        return data["error"] ?? "Failed to reset password";
      }
    } catch (e) {
      return "Server error: $e";
    }
  }

  // ================= LOGOUT =================
  Future<void> logout() async {
    await AuthService.logout();
  }
}
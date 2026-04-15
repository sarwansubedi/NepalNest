import 'dart:convert';
import 'dart:io';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';
import '../models/review_model.dart';

class ApiService {
  static const String baseUrl =
      "https://nepalnest-backend.onrender.com/api";

  // ================= CATEGORY =================
  static Future<List<Category>> fetchCategories() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/categories/"),
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => Category.fromJson(json)).toList();
      }

      print("Category fetch failed: ${response.body}");
      return [];
    } catch (e) {
      print("Category error: $e");
      return [];
    }
  }

  // ================= PRODUCTS =================
  static Future<List<Product>> fetchProducts() async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/products/"),
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => Product.fromJson(json)).toList();
      }

      print("Product fetch failed: ${response.body}");
      return [];
    } catch (e) {
      print("Product error: $e");
      return [];
    }
  }

  // ================= ADD TO CART =================
  static Future<Map<String, dynamic>> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) {
        return {
          "success": false,
          "message": "Please login first",
        };
      }

      final response = await http.post(
        Uri.parse("$baseUrl/cart/add/"),
        headers: {
          "Content-Type": "application/json",
        },
        body: jsonEncode({
          "user_id": userId,
          "product_id": productId,
          "quantity": quantity,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data["message"] ?? "Product added",
        };
      } else {
        return {
          "success": false,
          "message": data["error"] ?? "Failed",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Error: $e",
      };
    }
  }

  // ================= FETCH REVIEWS =================
  static Future<List<ReviewModel>> fetchReviews(int productId) async {
    try {
      final response = await http.get(
        Uri.parse("$baseUrl/products/$productId/reviews/"),
      );

      if (response.statusCode == 200) {
        final List data = jsonDecode(response.body);
        return data.map((json) => ReviewModel.fromJson(json)).toList();
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // ================= ADD REVIEW =================
  static Future<Map<String, dynamic>> addReview({
    required int productId,
    required int rating,
    required String comment,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) {
        return {"success": false, "message": "Login required"};
      }

      final response = await http.post(
        Uri.parse("$baseUrl/products/$productId/add-review/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "rating": rating,
          "comment": comment,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {"success": true, "data": data};
      } else {
        return {
          "success": false,
          "message": data["error"] ?? "Failed to add review",
        };
      }
    } catch (e) {
      return {"success": false, "message": "$e"};
    }
  }

  // ================= VIEW CART =================
  static Future<Map<String, dynamic>?> fetchCart() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) return null;

      final response = await http.get(
        Uri.parse("$baseUrl/cart/$userId/"),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // ================= REMOVE CART =================
  static Future<bool> removeCartItem(int id) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/cart/remove/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({"cart_item_id": id}),
      );

      return response.statusCode == 200;
    } catch (e) {
      return false;
    }
  }

  // ================= ORDERS =================
  static Future<List<dynamic>> fetchOrders() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) return [];

      final response = await http.get(
        Uri.parse("$baseUrl/orders/$userId/"),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      print("Orders fetch failed: ${response.body}");
      return [];
    } catch (e) {
      print("Orders error: $e");
      return [];
    }
  }

  // ================= REFUND REQUEST =================
  static Future<Map<String, dynamic>> submitRefund({
    required int userId,
    required int orderId,
    String? orderItemId,
    required String trackingId,
    required String reason,
    File? image,
  }) async {
    try {
      final request = http.MultipartRequest(
        'POST',
        Uri.parse("$baseUrl/refund/"),
      );

      request.fields['user_id'] = userId.toString();
      request.fields['order'] = orderId.toString();
      request.fields['tracking_id'] = trackingId;
      request.fields['reason'] = reason;

      if (orderItemId != null && orderItemId.isNotEmpty) {
        request.fields['order_item'] = orderItemId;
      }

      if (image != null) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'refund_image',
            image.path,
          ),
        );
      }

      final streamedResponse = await request.send();
      final response = await http.Response.fromStream(streamedResponse);

      Map<String, dynamic> data = {};
      try {
        data = jsonDecode(response.body);
      } catch (_) {}

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "message": data["message"] ?? "Refund request submitted successfully",
          "data": data["data"],
        };
      } else {
        return {
          "success": false,
          "message": data["error"] ?? "Failed to submit refund request",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Error: $e",
      };
    }
  }

  // ================= FETCH USER REFUNDS =================
  static Future<List<dynamic>> fetchRefunds() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) return [];

      final response = await http.get(
        Uri.parse("$baseUrl/refunds/$userId/"),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      print("Refund fetch failed: ${response.body}");
      return [];
    } catch (e) {
      print("Refund fetch error: $e");
      return [];
    }
  }

  // ================= AI CHAT =================
  static Future<String> sendMessageToAI(String message) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      final response = await http.post(
        Uri.parse("$baseUrl/support-chat/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "message": message,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return data["reply"] ?? "";
      } else {
        return data["error"] ?? "Error";
      }
    } catch (e) {
      return "Error: $e";
    }
  }

  // ================= DISCOUNT =================
  static Future<Map<String, dynamic>?> validateDiscount(
    String code,
    double subtotal,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/validate-discount/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "subtotal": subtotal,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // ================= GIFT CARD VALIDATE =================
  static Future<Map<String, dynamic>?> validateGiftCard(
    String code,
    double amount,
  ) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/validate-gift-card/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "amount": amount,
        }),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return null;
    } catch (e) {
      return null;
    }
  }

  // ================= CREATE GIFT CARD =================
  static Future<Map<String, dynamic>> createGiftCard({
    required int userId,
    required String senderName,
    required String receiverName,
    required String receiverEmail,
    required String amount,
    required String message,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/gift-cards/create/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "sender_name": senderName,
          "receiver_name": receiverName,
          "receiver_email": receiverEmail,
          "amount": amount,
          "message": message,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "data": data,
          "payment_url": data["payment_url"],
          "gift_card_code": data["gift_card_code"],
          "message": data["message"] ?? "Gift card created successfully",
        };
      } else {
        return {
          "success": false,
          "message": data["error"] ?? "Failed to create gift card",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Error: $e",
      };
    }
  }

  // ================= SAVED ADDRESS =================
  static Future<List<dynamic>> fetchSavedAddresses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) return [];

      final response = await http.get(
        Uri.parse("$baseUrl/saved-address/$userId/"),
      );

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }

      return [];
    } catch (e) {
      return [];
    }
  }

  // ================= CHECKOUT =================
  static Future<Map<String, dynamic>?> checkout({
    required int userId,
    required String fullName,
    required String phone,
    required String address,
    required String city,
    required String state,
    required String postal,
    required String country,
    String? discount,
    String? gift,
    bool saveAddress = false,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String email = prefs.getString("email") ?? "";

      final response = await http.post(
        Uri.parse("$baseUrl/checkout/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "full_name": fullName,
          "email": email,
          "phone": phone,
          "address": address,
          "shipping_full_name": fullName,
          "shipping_phone": phone,
          "shipping_address_line": address,
          "shipping_city": city,
          "shipping_state": state,
          "shipping_postal_code": postal,
          "shipping_country": country,
          "discount_code": discount ?? "",
          "gift_card_code": gift ?? "",
          "save_address_for_future": saveAddress,
        }),
      );

      if (response.statusCode == 200 || response.statusCode == 201) {
        return jsonDecode(response.body);
      }

      return null;
    } catch (e) {
      return null;
    }
  }
}
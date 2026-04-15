import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class CartService {
  static const String baseUrl =
      "https://nepalnest-backend.onrender.com/api";

  static Future<int?> getUserId() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt("user_id");
  }

  static Future<Map<String, dynamic>> addToCart({
    required int productId,
    int quantity = 1,
  }) async {
    final userId = await getUserId();

    if (userId == null) {
      return {
        "success": false,
        "message": "User not logged in",
      };
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/cart/add/"),
        headers: {"Content-Type": "application/json"},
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
          "message": data["message"] ?? "Added to cart",
        };
      } else {
        return {
          "success": false,
          "message": data["error"] ?? "Failed to add to cart",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Cart API error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> fetchCart() async {
    final userId = await getUserId();

    if (userId == null) {
      return {
        "success": false,
        "message": "User not logged in",
        "items": [],
        "total_price": 0,
      };
    }

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/cart/$userId/"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return {
          "success": true,
          "items": data["items"] ?? [],
          "total_price": data["total_price"] ?? 0,
        };
      } else {
        return {
          "success": false,
          "message": "Failed to load cart",
          "items": [],
          "total_price": 0,
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Cart API error: $e",
        "items": [],
        "total_price": 0,
      };
    }
  }

  static Future<Map<String, dynamic>> removeFromCart({
    required int cartItemId,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/cart/remove/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "cart_item_id": cartItemId,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data["message"] ?? "Item removed from cart",
        };
      } else {
        return {
          "success": false,
          "message": data["error"] ?? "Failed to remove item",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Remove cart error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> validateDiscount({
    required String code,
    required double subtotal,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/validate-discount/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "subtotal": subtotal,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data["message"] ?? "Discount valid",
          "data": data,
        };
      } else {
        return {
          "success": false,
          "message": data["code"]?.toString() ??
              data["error"]?.toString() ??
              "Discount validation failed",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Discount validation error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> validateGiftCard({
    required String code,
    required double amount,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/validate-gift-card/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "amount": amount,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "message": data["message"] ?? "Gift card valid",
          "data": data,
        };
      } else {
        return {
          "success": false,
          "message": data["code"]?.toString() ??
              data["error"]?.toString() ??
              "Gift card validation failed",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Gift card validation error: $e",
      };
    }
  }

  static Future<Map<String, dynamic>> fetchSavedAddresses() async {
    final userId = await getUserId();

    if (userId == null) {
      return {
        "success": false,
        "message": "User not logged in",
        "addresses": [],
      };
    }

    try {
      final response = await http.get(
        Uri.parse("$baseUrl/saved-address/$userId/"),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        return {
          "success": true,
          "addresses": data,
        };
      } else {
        return {
          "success": false,
          "message": "Failed to load addresses",
          "addresses": [],
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Saved address error: $e",
        "addresses": [],
      };
    }
  }

  static Future<Map<String, dynamic>> checkout({
    required String fullName,
    required String email,
    required String phone,
    required String address,
    required String city,
    required String state,
    required String postalCode,
    required String country,
    String discountCode = "",
    String giftCardCode = "",
    bool saveAddressForFuture = false,
  }) async {
    final userId = await getUserId();

    if (userId == null) {
      return {
        "success": false,
        "message": "User not logged in",
      };
    }

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/checkout/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,

          // old/basic fields
          "full_name": fullName,
          "email": email,
          "phone": phone,
          "address": address,

          // new shipping fields
          "shipping_full_name": fullName,
          "shipping_phone": phone,
          "shipping_address_line": address,
          "shipping_city": city,
          "shipping_state": state,
          "shipping_postal_code": postalCode,
          "shipping_country": country,
          "save_address_for_future": saveAddressForFuture,

          // new promo fields
          "discount_code": discountCode,
          "gift_card_code": giftCardCode,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200 || response.statusCode == 201) {
        return {
          "success": true,
          "message": data["message"] ?? "Checkout created",
          "payment_url": data["payment_url"],
          "tracking_number": data["tracking_number"],
          "subtotal_amount": data["subtotal_amount"],
          "discount_amount": data["discount_amount"],
          "gift_card_amount": data["gift_card_amount"],
          "total_amount": data["total_amount"],
          "payment_status": data["payment_status"],
          "order_status": data["order_status"],
        };
      } else {
        return {
          "success": false,
          "message": data["error"] ?? "Checkout failed",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Checkout error: $e",
      };
    }
  }
}
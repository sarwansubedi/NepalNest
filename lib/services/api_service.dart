import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:nepalnest/models/category_model.dart';
import 'package:nepalnest/models/product_model.dart';

class ApiService {
  // ✅ Render backend
  static const String baseUrl =
      "https://nepalnest-backend.onrender.com/api";

  // ✅ For images (/media/...)
  static const String imageBaseUrl =
      "https://nepalnest-backend.onrender.com";

  // ===================== CATEGORIES =====================
  static Future<List<Category>> fetchCategories() async {
    final response = await http.get(Uri.parse("$baseUrl/categories/"));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Category.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load categories");
    }
  }

  // ===================== PRODUCTS =====================
  static Future<List<Product>> fetchProducts() async {
    final response = await http.get(Uri.parse("$baseUrl/products/"));

    if (response.statusCode == 200) {
      final List data = jsonDecode(response.body);
      return data.map((e) => Product.fromJson(e)).toList();
    } else {
      throw Exception("Failed to load products");
    }
  }
}

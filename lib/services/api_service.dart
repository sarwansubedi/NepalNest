import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/category_model.dart';
import '../models/product_model.dart';

class ApiService {

  static const String baseUrl =
      "https://nepalnest-backend.onrender.com";

  // ================= CATEGORY =================

  static Future<List<Category>> fetchCategories() async {

    try {

      final response = await http.get(
        Uri.parse("$baseUrl/api/categories/")
      );

      if (response.statusCode == 200) {

        final List data =
            jsonDecode(response.body);

        return data
            .map((json) =>
                Category.fromJson(json))
            .toList();

      }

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
        Uri.parse("$baseUrl/api/products/")
      );

      if (response.statusCode == 200) {

        final List data =
            jsonDecode(response.body);

        return data
            .map((json) =>
                Product.fromJson(json))
            .toList();

      }

      return [];

    } catch (e) {

      print("Product error: $e");

      return [];

    }

  }

}

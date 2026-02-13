import 'package:nepalnest/models/category_model.dart';

class Product {
  final int id;
  final String name;
  final String details;
  final String price;
  final String image;
  final Category category;

  Product({
    required this.id,
    required this.name,
    required this.details,
    required this.price,
    required this.image,
    required this.category,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'],
      name: json['name'],
      details: json['details'],
      price: json['price'],
      image: json['image'],
      category: Category.fromJson(json['category']),
    );
  }
}

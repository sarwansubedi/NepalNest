class Product {
  final int id;
  final String name;
  final String description;
  final double price;
  final String image;
  final int category;
  final String categoryName;
  final int stockQuantity;
  final bool isActive;
  final int lowStockThreshold;
  final bool isInStock;
  final String stockStatus;
  final double averageRating;
  final int reviewCount;

  Product({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.image,
    required this.category,
    required this.categoryName,
    required this.stockQuantity,
    required this.isActive,
    required this.lowStockThreshold,
    required this.isInStock,
    required this.stockStatus,
    required this.averageRating,
    required this.reviewCount,
  });

  factory Product.fromJson(Map<String, dynamic> json) {
    return Product(
      id: json['id'] ?? 0,
      name: json['name'] ?? '',
      description: json['description'] ?? '',

      // 🔥 FIX: handle string or int safely
      price: double.tryParse(json['price'].toString()) ?? 0.0,

      image: json['image'] ?? '',
      category: json['category'] ?? 0,
      categoryName: json['category_name'] ?? '',
      stockQuantity: json['stock_quantity'] ?? 0,
      isActive: json['is_active'] ?? true,
      lowStockThreshold: json['low_stock_threshold'] ?? 5,
      isInStock: json['is_in_stock'] ?? false,
      stockStatus: json['stock_status'] ?? 'Out of Stock',

      // 🔥 FIX: safe parsing
      averageRating:
          double.tryParse(json['average_rating'].toString()) ?? 0.0,

      reviewCount: json['review_count'] ?? 0,
    );
  }
}
class Product {

  final int id;
  final String name;
  final String details;
  final double price;
  final String image;
  final int category;

  Product({
    required this.id,
    required this.name,
    required this.details,
    required this.price,
    required this.image,
    required this.category,
  });

  // FROM JSON (API → Flutter)
  factory Product.fromJson(Map<String, dynamic> json) {

    return Product(

      id: json['id'] ?? 0,

      name: json['name'] ?? "",

      details: json['details'] ?? "",

      price: double.tryParse(
        json['price'].toString()
      ) ?? 0.0,

      image: json['image'] ?? "",   // FULL Cloudinary URL

      category: json['category'] ?? 0,

    );

  }

  // TO JSON (Flutter → API)
  Map<String, dynamic> toJson() {

    return {

      "id": id,

      "name": name,

      "details": details,

      "price": price,

      "image": image,

      "category": category,

    };

  }

}

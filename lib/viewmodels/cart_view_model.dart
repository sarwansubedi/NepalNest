import 'package:flutter/material.dart';
import '../models/product_model.dart';

class CartViewModel extends ChangeNotifier {
  final List<Product> _items = [];

  List<Product> get items => _items;

  void addToCart(Product product) {
    _items.add(product);
    notifyListeners();
  }

  void removeFromCart(Product product) {
    _items.remove(product);
    notifyListeners();
  }

  int get totalItems => _items.length;
}

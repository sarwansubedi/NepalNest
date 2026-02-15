import 'product_model.dart';

class CartItem {

  final Product product;

  int quantity;

  CartItem({
    required this.product,
    this.quantity = 1,
  });

  // TOTAL PRICE OF THIS ITEM
  double get totalPrice {

    return product.price * quantity;

  }

}

import '../models/cart_item.dart';
import '../models/product_model.dart';

class CartService {

  // PRIVATE CART LIST
  static final List<CartItem> _cartItems = [];



  // GET CART ITEMS
  static List<CartItem> getCartItems() {

    return _cartItems;

  }



  // ADD TO CART
  static void addToCart(Product product) {

    final index = _cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index != -1) {

      // already exists → increase quantity
      _cartItems[index].quantity++;

    } else {

      // new product
      _cartItems.add(
        CartItem(
          product: product,
          quantity: 1,
        ),
      );

    }

  }



  // INCREASE QUANTITY
  static void increaseQuantity(Product product) {

    final index = _cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index != -1) {

      _cartItems[index].quantity++;

    }

  }



  // DECREASE QUANTITY
  static void decreaseQuantity(Product product) {

    final index = _cartItems.indexWhere(
      (item) => item.product.id == product.id,
    );

    if (index != -1) {

      if (_cartItems[index].quantity > 1) {

        _cartItems[index].quantity--;

      } else {

        _cartItems.removeAt(index);

      }

    }

  }



  // REMOVE ITEM
  static void removeFromCart(Product product) {

    _cartItems.removeWhere(
      (item) => item.product.id == product.id,
    );

  }



  // CLEAR CART
  static void clearCart() {

    _cartItems.clear();

  }



  // GET TOTAL PRICE
  static double getTotal() {

    double total = 0;

    for (var item in _cartItems) {

      total += item.totalPrice;

    }

    return total;

  }



  // GET TOTAL ITEMS COUNT
  static int getTotalItems() {

    int total = 0;

    for (var item in _cartItems) {

      total += item.quantity;

    }

    return total;

  }

}

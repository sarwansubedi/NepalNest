import 'package:flutter/material.dart';
import '../services/cart_service.dart';
import '../models/cart_item.dart';
import '../theme/app_colors.dart';

class CartPage extends StatefulWidget {

  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();

}

class _CartPageState extends State<CartPage> {

  List<CartItem> cartItems = [];



  @override
  void initState() {

    super.initState();
    loadCart();

  }



  void loadCart() {

    setState(() {

      cartItems = CartService.getCartItems();

    });

  }



  @override
  Widget build(BuildContext context) {

    double total = CartService.getTotal();

    return Scaffold(

      backgroundColor: AppColors.background,

      appBar: AppBar(
        title: const Text("My Cart"),
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
      ),

      body: cartItems.isEmpty
          ? const Center(
              child: Text(
                "Your cart is empty",
                style: TextStyle(fontSize: 16),
              ),
            )
          : Column(

              children: [

                // CART ITEMS LIST
                Expanded(

                  child: ListView.builder(

                    itemCount: cartItems.length,

                    itemBuilder: (context, index) {

                      final item = cartItems[index];

                      return Card(

                        margin: const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),

                        child: Padding(

                          padding: const EdgeInsets.all(10),

                          child: Row(

                            children: [

                              // IMAGE
                              ClipRRect(

                                borderRadius:
                                    BorderRadius.circular(8),

                                child: Image.network(

                                  item.product.image,

                                  width: 70,
                                  height: 70,
                                  fit: BoxFit.cover,

                                  errorBuilder:
                                      (context, error, stackTrace) {

                                    return Container(
                                      width: 70,
                                      height: 70,
                                      color: Colors.grey[300],
                                      child: const Icon(Icons.image),
                                    );

                                  },

                                ),

                              ),

                              const SizedBox(width: 12),

                              // DETAILS
                              Expanded(

                                child: Column(

                                  crossAxisAlignment:
                                      CrossAxisAlignment.start,

                                  children: [

                                    Text(
                                      item.product.name,
                                      style: const TextStyle(
                                        fontWeight:
                                            FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),

                                    const SizedBox(height: 4),

                                    Text(
                                      "\$${item.product.price.toStringAsFixed(2)}",
                                      style: const TextStyle(
                                        color:
                                            AppColors.primaryRed,
                                      ),
                                    ),

                                    const SizedBox(height: 6),

                                    Row(

                                      children: [

                                        // DECREASE
                                        IconButton(
                                          icon: const Icon(
                                              Icons.remove),
                                          onPressed: () {

                                            CartService
                                                .decreaseQuantity(
                                              item.product,
                                            );

                                            loadCart();

                                          },
                                        ),

                                        Text(
                                          item.quantity.toString(),
                                          style:
                                              const TextStyle(
                                            fontSize: 16,
                                          ),
                                        ),

                                        // INCREASE
                                        IconButton(
                                          icon: const Icon(
                                              Icons.add),
                                          onPressed: () {

                                            CartService
                                                .increaseQuantity(
                                              item.product,
                                            );

                                            loadCart();

                                          },
                                        ),

                                      ],

                                    ),

                                  ],

                                ),

                              ),

                              // DELETE BUTTON
                              IconButton(
                                icon: const Icon(
                                  Icons.delete,
                                  color: Colors.red,
                                ),
                                onPressed: () {

                                  CartService.removeFromCart(
                                      item.product);

                                  loadCart();

                                },
                              ),

                            ],

                          ),

                        ),

                      );

                    },

                  ),

                ),

                // TOTAL + CHECKOUT
                Container(

                  padding: const EdgeInsets.all(16),

                  decoration: const BoxDecoration(
                    color: Colors.white,
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black12,
                        blurRadius: 4,
                      ),
                    ],
                  ),

                  child: Column(

                    children: [

                      Row(

                        mainAxisAlignment:
                            MainAxisAlignment.spaceBetween,

                        children: [

                          const Text(
                            "Total:",
                            style: TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                            ),
                          ),

                          Text(
                            "\$${total.toStringAsFixed(2)}",
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.bold,
                              color: AppColors.primaryRed,
                            ),
                          ),

                        ],

                      ),

                      const SizedBox(height: 10),

                      SizedBox(

                        width: double.infinity,

                        height: 50,

                        child: ElevatedButton(

                          style: ElevatedButton.styleFrom(
                            backgroundColor:
                                AppColors.primaryRed,
                          ),

                          onPressed: () {

                            CartService.clearCart();

                            loadCart();

                            ScaffoldMessenger.of(context)
                                .showSnackBar(

                              const SnackBar(
                                content: Text(
                                  "Checkout successful!",
                                ),
                              ),

                            );

                          },

                          child: const Text(
                            "Checkout",
                            style: TextStyle(
                              fontSize: 16,
                              color: Colors.white,
                            ),
                          ),

                        ),

                      ),

                    ],

                  ),

                ),

              ],

            ),

    );

  }

}

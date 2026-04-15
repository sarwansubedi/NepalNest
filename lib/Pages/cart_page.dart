import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

import '../theme/app_colors.dart';
import 'checkout_page.dart';
import '../models/user_profile_model.dart';

class CartPage extends StatefulWidget {
  const CartPage({super.key});

  @override
  State<CartPage> createState() => _CartPageState();
}

class _CartPageState extends State<CartPage> {
  static const String baseUrl =
      "https://nepalnest-backend.onrender.com/api";

  List cartItems = [];
  bool isLoading = true;
  bool isCheckingOut = false;
  Set<int> updatingItemIds = {};
  String totalPrice = "0";

  @override
  void initState() {
    super.initState();
    loadCart();
  }

  Future<void> loadCart() async {
    setState(() {
      isLoading = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final userId = prefs.getInt("user_id");

      if (userId == null) {
        setState(() {
          cartItems = [];
          totalPrice = "0";
          isLoading = false;
        });
        return;
      }

      final response = await http.get(
        Uri.parse("$baseUrl/cart/$userId/"),
      );

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);

        setState(() {
          cartItems = data["items"] ?? [];
          totalPrice = data["total_price"].toString();
          isLoading = false;
        });
      } else {
        setState(() {
          cartItems = [];
          totalPrice = "0";
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        cartItems = [];
        totalPrice = "0";
        isLoading = false;
      });
    }
  }

  Future<void> removeItem(int cartItemId, {bool showMessage = true}) async {
    try {
      final response = await http.post(
        Uri.parse("$baseUrl/cart/remove/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "cart_item_id": cartItemId,
        }),
      );

      final data = jsonDecode(response.body);

      if (!mounted) return;

      if (showMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              response.statusCode == 200
                  ? (data["message"] ?? "Item removed")
                  : (data["error"] ?? "Failed to remove item"),
            ),
            backgroundColor:
                response.statusCode == 200 ? Colors.green : Colors.red,
          ),
        );
      }

      await loadCart();
    } catch (e) {
      if (!mounted) return;

      if (showMessage) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text("Remove failed: $e"),
            backgroundColor: Colors.red,
          ),
        );
      }
    }
  }

  Future<Map<String, dynamic>> addToCartDirect({
    required int productId,
    required int quantity,
  }) async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) {
        return {
          "success": false,
          "message": "Please login first",
        };
      }

      final response = await http.post(
        Uri.parse("$baseUrl/cart/add/"),
        headers: {
          "Content-Type": "application/json",
        },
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
          "message": data["message"] ?? "Product added to cart",
        };
      } else {
        return {
          "success": false,
          "message": data["error"] ?? "Failed to update cart",
        };
      }
    } catch (e) {
      return {
        "success": false,
        "message": "Cart update error: $e",
      };
    }
  }

  Future<void> increaseQuantity(Map item) async {
    final cartItemId = item["id"];
    final productId = item["product"];

    setState(() {
      updatingItemIds.add(cartItemId);
    });

    final result = await addToCartDirect(
      productId: productId,
      quantity: 1,
    );

    if (!mounted) return;

    setState(() {
      updatingItemIds.remove(cartItemId);
    });

    if (result["success"] == true) {
      await loadCart();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(result["message"] ?? "Failed to increase quantity"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> decreaseQuantity(Map item) async {
    final cartItemId = item["id"];
    final productId = item["product"];
    final int currentQty = item["quantity"] ?? 1;

    setState(() {
      updatingItemIds.add(cartItemId);
    });

    if (currentQty <= 1) {
      await removeItem(cartItemId, showMessage: false);

      if (!mounted) return;

      setState(() {
        updatingItemIds.remove(cartItemId);
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Item removed from cart"),
          backgroundColor: Colors.green,
        ),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final int? userId = prefs.getInt("user_id");

    if (userId == null) {
      if (!mounted) return;
      setState(() {
        updatingItemIds.remove(cartItemId);
      });
      return;
    }

    final removeResponse = await http.post(
      Uri.parse("$baseUrl/cart/remove/"),
      headers: {"Content-Type": "application/json"},
      body: jsonEncode({
        "cart_item_id": cartItemId,
      }),
    );

    if (removeResponse.statusCode != 200) {
      if (!mounted) return;
      setState(() {
        updatingItemIds.remove(cartItemId);
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Failed to decrease quantity"),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    final addResult = await addToCartDirect(
      productId: productId,
      quantity: currentQty - 1,
    );

    if (!mounted) return;

    setState(() {
      updatingItemIds.remove(cartItemId);
    });

    if (addResult["success"] == true) {
      await loadCart();
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(addResult["message"] ?? "Failed to decrease quantity"),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  Future<void> _goToCheckoutPage() async {
    try {
      setState(() {
        isCheckingOut = true;
      });

      final prefs = await SharedPreferences.getInstance();

      final userProfile = UserProfile(
        fullName: prefs.getString("full_name") ?? "",
        email: prefs.getString("email") ?? "",
        phone: prefs.getString("phone") ?? "",
        address: prefs.getString("address") ?? "",
        city: "",
      );

      if (!mounted) return;

      await Navigator.push(
        context,
        MaterialPageRoute(
          builder: (_) => CheckoutPage(
            userProfile: userProfile,
          ),
        ),
      );

      await loadCart();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text("Checkout open error: $e"),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isCheckingOut = false;
        });
      }
    }
  }

  Future<void> _confirmRemoveItem(int cartItemId) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text("Remove Item"),
        content: const Text("Are you sure you want to remove this item?"),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text("Cancel"),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text("Remove"),
          ),
        ],
      ),
    );

    if (confirm == true) {
      await removeItem(cartItemId);
    }
  }

  Widget buildQuantityControls(Map item) {
    final cartItemId = item["id"];
    final int quantity = item["quantity"] ?? 1;
    final bool isUpdating = updatingItemIds.contains(cartItemId);

    return Container(
      decoration: BoxDecoration(
        color: AppColors.background,
        borderRadius: BorderRadius.circular(10),
      ),
      child: isUpdating
          ? const Padding(
              padding: EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: SizedBox(
                width: 18,
                height: 18,
                child: CircularProgressIndicator(strokeWidth: 2),
              ),
            )
          : Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                IconButton(
                  onPressed: () => decreaseQuantity(item),
                  icon: const Icon(Icons.remove_circle_outline),
                  color: AppColors.primaryRed,
                ),
                Text(
                  quantity.toString(),
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),
                ),
                IconButton(
                  onPressed: () => increaseQuantity(item),
                  icon: const Icon(Icons.add_circle_outline),
                  color: AppColors.primaryRed,
                ),
              ],
            ),
    );
  }

  Widget buildCartItem(Map item) {
    final image = item["product_image"];
    final name = item["product_name"] ?? "Product";
    final quantity = item["quantity"] ?? 0;
    final price = double.tryParse(item["product_price"].toString()) ?? 0.0;
    final subtotal = price * quantity;

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      child: Padding(
        padding: const EdgeInsets.all(10),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            image != null && image.toString().isNotEmpty
                ? ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: Image.network(
                      image,
                      width: 70,
                      height: 70,
                      fit: BoxFit.cover,
                      errorBuilder: (_, _, _) => Container(
                        width: 70,
                        height: 70,
                        color: Colors.grey.shade200,
                        child: const Icon(Icons.broken_image),
                      ),
                    ),
                  )
                : Container(
                    width: 70,
                    height: 70,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade200,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(Icons.image),
                  ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    name,
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                      fontSize: 15,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    "Unit Price: \$ ${price.toStringAsFixed(2)}",
                    style: const TextStyle(color: AppColors.textGray),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    "Subtotal: \$ ${subtotal.toStringAsFixed(2)}",
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: AppColors.accentGreen,
                    ),
                  ),
                  const SizedBox(height: 10),
                  buildQuantityControls(item),
                ],
              ),
            ),
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              onPressed: () => _confirmRemoveItem(item["id"]),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildBottomSection() {
    return Container(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 20),
      decoration: const BoxDecoration(
        color: AppColors.white,
        borderRadius: BorderRadius.vertical(top: Radius.circular(18)),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                "${cartItems.length} item${cartItems.length == 1 ? "" : "s"}",
                style: const TextStyle(
                  fontSize: 15,
                  color: AppColors.textGray,
                  fontWeight: FontWeight.w600,
                ),
              ),
              const Spacer(),
              Text(
                "\$ $totalPrice",
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: AppColors.accentGreen,
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            height: 50,
            child: ElevatedButton(
              onPressed: cartItems.isEmpty || isCheckingOut
                  ? null
                  : _goToCheckoutPage,
              style: ElevatedButton.styleFrom(
                backgroundColor: AppColors.primaryRed,
                foregroundColor: Colors.white,
                disabledBackgroundColor: Colors.grey,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              child: isCheckingOut
                  ? const SizedBox(
                      width: 22,
                      height: 22,
                      child: CircularProgressIndicator(
                        color: Colors.white,
                        strokeWidth: 2.5,
                      ),
                    )
                  : const Text(
                      "Checkout",
                      style: TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyCart() {
    return const Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.shopping_cart_outlined,
            size: 70,
            color: Colors.grey,
          ),
          SizedBox(height: 12),
          Text(
            "Your cart is empty",
            style: TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: AppColors.textDark,
            ),
          ),
          SizedBox(height: 6),
          Text(
            "Add items to get started",
            style: TextStyle(color: AppColors.textGray),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        title: const Text("Cart"),
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
      ),
      body: isLoading
          ? const Center(child: CircularProgressIndicator())
          : cartItems.isEmpty
              ? buildEmptyCart()
              : Column(
                  children: [
                    Expanded(
                      child: RefreshIndicator(
                        onRefresh: loadCart,
                        child: ListView.builder(
                          itemCount: cartItems.length,
                          itemBuilder: (context, index) {
                            return buildCartItem(cartItems[index]);
                          },
                        ),
                      ),
                    ),
                    buildBottomSection(),
                  ],
                ),
    );
  }
}
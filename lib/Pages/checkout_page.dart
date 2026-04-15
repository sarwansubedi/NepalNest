import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import 'package:nepalnest/models/user_profile_model.dart';
import 'package:nepalnest/theme/app_colors.dart';

class CheckoutPage extends StatefulWidget {
  final UserProfile userProfile;

  const CheckoutPage({
    super.key,
    required this.userProfile,
  });

  @override
  State<CheckoutPage> createState() => _CheckoutPageState();
}

class _CheckoutPageState extends State<CheckoutPage> {
  static const String baseUrl =
      "https://nepalnest-backend.onrender.com/api";

  late TextEditingController fullNameController;
  late TextEditingController emailController;
  late TextEditingController phoneController;
  late TextEditingController cityController;
  late TextEditingController addressController;
  late TextEditingController stateController;
  late TextEditingController postalCodeController;
  late TextEditingController countryController;
  late TextEditingController discountCodeController;
  late TextEditingController giftCardCodeController;

  bool saveAddressForFuture = false;
  bool useProfileAddress = false;
  bool isPlacingOrder = false;
  bool isApplyingDiscount = false;
  bool isApplyingGiftCard = false;
  bool isLoadingSummary = true;

  double subtotal = 0.0;
  double discountAmount = 0.0;
  double giftCardAmount = 0.0;
  double finalTotal = 0.0;

  String appliedDiscountCode = "";
  String appliedGiftCardCode = "";

  String originalFullName = "";
  String originalEmail = "";
  String originalPhone = "";
  String originalAddress = "";
  String originalCity = "";

  @override
  void initState() {
    super.initState();

    originalFullName = widget.userProfile.fullName;
    originalEmail = widget.userProfile.email;
    originalPhone = widget.userProfile.phone;
    originalAddress = widget.userProfile.address;
    originalCity = widget.userProfile.city;

    fullNameController = TextEditingController(text: originalFullName);
    emailController = TextEditingController(text: originalEmail);
    phoneController = TextEditingController(text: originalPhone);
    cityController = TextEditingController(text: originalCity);
    addressController = TextEditingController(text: originalAddress);
    stateController = TextEditingController();
    postalCodeController = TextEditingController();
    countryController = TextEditingController(text: "Nepal");
    discountCodeController = TextEditingController();
    giftCardCodeController = TextEditingController();

    loadCartSummary();
  }

  @override
  void dispose() {
    fullNameController.dispose();
    emailController.dispose();
    phoneController.dispose();
    cityController.dispose();
    addressController.dispose();
    stateController.dispose();
    postalCodeController.dispose();
    countryController.dispose();
    discountCodeController.dispose();
    giftCardCodeController.dispose();
    super.dispose();
  }

  Future<void> loadCartSummary() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) {
        throw "Please login first";
      }

      final response = await http.get(
        Uri.parse("$baseUrl/cart/$userId/"),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        final cartTotal = data["total_price"];
        subtotal = double.tryParse(cartTotal.toString()) ?? 0.0;
        finalTotal = subtotal;
      } else {
        throw data["error"] ?? "Failed to load cart";
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text("Cart summary error: $e")),
        );
      }
    } finally {
      if (mounted) {
        setState(() {
          isLoadingSummary = false;
        });
      }
    }
  }

  void applyProfileAddressFields() {
    setState(() {
      fullNameController.text = originalFullName;
      emailController.text = originalEmail;
      phoneController.text = originalPhone;
      cityController.text = originalCity;
      addressController.text = originalAddress;
    });
  }

  Future<void> applyDiscountCode() async {
    final code = discountCodeController.text.trim();

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter discount code first")),
      );
      return;
    }

    setState(() {
      isApplyingDiscount = true;
    });

    try {
      final response = await http.post(
        Uri.parse("$baseUrl/validate-discount/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "subtotal": subtotal,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          discountAmount =
              double.tryParse(data["discount_amount"].toString()) ?? 0.0;
          appliedDiscountCode = code;
          giftCardAmount = 0.0;
          appliedGiftCardCode = "";
          giftCardCodeController.clear();
          finalTotal =
              double.tryParse(data["final_total"].toString()) ?? subtotal;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Discount code applied")),
        );
      } else {
        throw data["code"] ??
            data["error"] ??
            "Failed to apply discount code";
      }
    } catch (e) {
      setState(() {
        discountAmount = 0.0;
        appliedDiscountCode = "";
        finalTotal = subtotal;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Discount error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          isApplyingDiscount = false;
        });
      }
    }
  }

  Future<void> applyGiftCard() async {
    final code = giftCardCodeController.text.trim();

    if (code.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter gift card code first")),
      );
      return;
    }

    setState(() {
      isApplyingGiftCard = true;
    });

    try {
      final amountAfterDiscount = subtotal - discountAmount;

      final response = await http.post(
        Uri.parse("$baseUrl/validate-gift-card/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "code": code,
          "amount": amountAfterDiscount,
        }),
      );

      final data = jsonDecode(response.body);

      if (response.statusCode == 200) {
        setState(() {
          giftCardAmount =
              double.tryParse(data["gift_amount"].toString()) ?? 0.0;
          appliedGiftCardCode = code;
          finalTotal =
              double.tryParse(data["remaining_total"].toString()) ?? 0.0;
        });

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text("Gift card applied")),
        );
      } else {
        throw data["code"] ?? data["error"] ?? "Failed to apply gift card";
      }
    } catch (e) {
      setState(() {
        giftCardAmount = 0.0;
        appliedGiftCardCode = "";
        finalTotal = subtotal - discountAmount;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Gift card error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          isApplyingGiftCard = false;
        });
      }
    }
  }

  void clearDiscount() {
    setState(() {
      discountAmount = 0.0;
      appliedDiscountCode = "";
      discountCodeController.clear();
      giftCardAmount = 0.0;
      appliedGiftCardCode = "";
      giftCardCodeController.clear();
      finalTotal = subtotal;
    });
  }

  void clearGiftCard() {
    setState(() {
      giftCardAmount = 0.0;
      appliedGiftCardCode = "";
      giftCardCodeController.clear();
      finalTotal = subtotal - discountAmount;
    });
  }

  Future<void> placeOrder() async {
    if (fullNameController.text.trim().isEmpty ||
        emailController.text.trim().isEmpty ||
        phoneController.text.trim().isEmpty ||
        cityController.text.trim().isEmpty ||
        addressController.text.trim().isEmpty ||
        countryController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Please fill all required checkout fields"),
        ),
      );
      return;
    }

    setState(() {
      isPlacingOrder = true;
    });

    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) {
        throw "Please login first";
      }

      final response = await http.post(
        Uri.parse("$baseUrl/checkout/"),
        headers: {"Content-Type": "application/json"},
        body: jsonEncode({
          "user_id": userId,
          "full_name": fullNameController.text.trim(),
          "email": emailController.text.trim(),
          "phone": phoneController.text.trim(),
          "address": addressController.text.trim(),
          "shipping_full_name": fullNameController.text.trim(),
          "shipping_phone": phoneController.text.trim(),
          "shipping_address_line": addressController.text.trim(),
          "shipping_city": cityController.text.trim(),
          "shipping_state": stateController.text.trim(),
          "shipping_postal_code": postalCodeController.text.trim(),
          "shipping_country": countryController.text.trim(),
          "save_address_for_future": saveAddressForFuture,
          "discount_code": appliedDiscountCode,
          "gift_card_code": appliedGiftCardCode,
        }),
      );

      print("Checkout status: ${response.statusCode}");
      print("Checkout response: ${response.body}");

      final data = jsonDecode(response.body);

      if (response.statusCode != 200 && response.statusCode != 201) {
        throw data["error"] ?? "Checkout failed";
      }

      final String? paymentUrl = data["payment_url"];
      print("Payment URL: $paymentUrl");

      if (paymentUrl != null && paymentUrl.isNotEmpty) {
        final Uri uri = Uri.parse(paymentUrl);

        final bool opened = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (!mounted) return;

        if (opened) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text(
                "Payment page opened. Complete payment, then come back and check Orders.",
              ),
            ),
          );
        } else {
          throw "Could not open payment page";
        }
      } else {
        if (!mounted) return;
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              data["message"] ?? "Order placed successfully",
            ),
          ),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) {
        setState(() {
          isPlacingOrder = false;
        });
      }
    }
  }

  Widget buildTextField(
    String hint,
    TextEditingController controller, {
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      maxLines: maxLines,
      decoration: InputDecoration(
        hintText: hint,
        filled: true,
        fillColor: AppColors.white,
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: BorderSide.none,
        ),
      ),
    );
  }

  Widget buildSummaryRow(String label, String value, {bool bold = false}) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            label,
            style: TextStyle(
              color: AppColors.textDark,
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              fontSize: bold ? 16 : 14,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              color: AppColors.textDark,
              fontWeight: bold ? FontWeight.bold : FontWeight.w500,
              fontSize: bold ? 16 : 14,
            ),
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
        backgroundColor: AppColors.primaryRed,
        title: const Text(
          "Checkout",
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: isLoadingSummary
          ? const Center(child: CircularProgressIndicator())
          : SingleChildScrollView(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    "Shipping Information",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: useProfileAddress,
                          activeColor: AppColors.primaryRed,
                          onChanged: (value) {
                            setState(() {
                              useProfileAddress = value ?? false;
                            });
                            if (useProfileAddress) {
                              applyProfileAddressFields();
                            }
                          },
                        ),
                        const Expanded(
                          child: Text(
                            "Use same address as profile",
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  buildTextField("Full Name", fullNameController),
                  const SizedBox(height: 12),
                  buildTextField("Email", emailController),
                  const SizedBox(height: 12),
                  buildTextField("Phone Number", phoneController),
                  const SizedBox(height: 12),
                  buildTextField("City / District", cityController),
                  const SizedBox(height: 12),
                  buildTextField("State / Province (Optional)", stateController),
                  const SizedBox(height: 12),
                  buildTextField("Postal Code (Optional)", postalCodeController),
                  const SizedBox(height: 12),
                  buildTextField("Country", countryController),
                  const SizedBox(height: 12),
                  buildTextField("Full Address", addressController, maxLines: 3),
                  const SizedBox(height: 14),
                  Container(
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Row(
                      children: [
                        Checkbox(
                          value: saveAddressForFuture,
                          activeColor: AppColors.primaryRed,
                          onChanged: (value) {
                            setState(() {
                              saveAddressForFuture = value ?? false;
                            });
                          },
                        ),
                        const Expanded(
                          child: Text(
                            "Save this address for future checkout",
                            style: TextStyle(
                              color: AppColors.textDark,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                  const Text(
                    "Discount Code",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: buildTextField(
                          "Enter discount code",
                          discountCodeController,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed:
                            isApplyingDiscount ? null : applyDiscountCode,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryRed,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        child: isApplyingDiscount
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text("Apply"),
                      ),
                    ],
                  ),
                  if (appliedDiscountCode.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: clearDiscount,
                      child: const Text("Remove Discount"),
                    ),
                  ],
                  const SizedBox(height: 18),
                  const Text(
                    "Gift Card",
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: buildTextField(
                          "Enter gift card code",
                          giftCardCodeController,
                        ),
                      ),
                      const SizedBox(width: 10),
                      ElevatedButton(
                        onPressed:
                            isApplyingGiftCard ? null : applyGiftCard,
                        style: ElevatedButton.styleFrom(
                          backgroundColor: AppColors.primaryRed,
                          foregroundColor: AppColors.white,
                          padding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 16,
                          ),
                        ),
                        child: isApplyingGiftCard
                            ? const SizedBox(
                                height: 18,
                                width: 18,
                                child: CircularProgressIndicator(
                                  color: Colors.white,
                                  strokeWidth: 2,
                                ),
                              )
                            : const Text("Apply"),
                      ),
                    ],
                  ),
                  if (appliedGiftCardCode.isNotEmpty) ...[
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: clearGiftCard,
                      child: const Text("Remove Gift Card"),
                    ),
                  ],
                  const SizedBox(height: 24),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          "Order Summary",
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                            color: AppColors.textDark,
                          ),
                        ),
                        const SizedBox(height: 14),
                        buildSummaryRow(
                          "Subtotal",
                          "\$${subtotal.toStringAsFixed(2)}",
                        ),
                        buildSummaryRow(
                          "Discount",
                          "- \$${discountAmount.toStringAsFixed(2)}",
                        ),
                        buildSummaryRow(
                          "Gift Card",
                          "- \$${giftCardAmount.toStringAsFixed(2)}",
                        ),
                        const Divider(),
                        buildSummaryRow(
                          "Final Total",
                          "\$${finalTotal.toStringAsFixed(2)}",
                          bold: true,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(14),
                    decoration: BoxDecoration(
                      color: AppColors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Row(
                      children: [
                        Icon(Icons.credit_card, color: AppColors.primaryRed),
                        SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            "Payment Method: Stripe",
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textDark,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 24),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: isPlacingOrder ? null : placeOrder,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryRed,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                      ),
                      child: isPlacingOrder
                          ? const SizedBox(
                              height: 22,
                              width: 22,
                              child: CircularProgressIndicator(
                                color: Colors.white,
                                strokeWidth: 2.5,
                              ),
                            )
                          : Text(
                              finalTotal <= 0
                                  ? "Place Order"
                                  : "Proceed to Payment",
                              style: const TextStyle(
                                color: AppColors.white,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                    ),
                  ),
                ],
              ),
            ),
    );
  }
}
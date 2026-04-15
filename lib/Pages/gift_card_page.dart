import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:url_launcher/url_launcher.dart';

import '../services/api_service.dart';
import '../theme/app_colors.dart';

class GiftCardPage extends StatefulWidget {
  const GiftCardPage({super.key});

  @override
  State<GiftCardPage> createState() => _GiftCardPageState();
}

class _GiftCardPageState extends State<GiftCardPage> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController receiverNameController =
      TextEditingController();
  final TextEditingController receiverEmailController =
      TextEditingController();
  final TextEditingController senderNameController =
      TextEditingController();
  final TextEditingController messageController =
      TextEditingController();
  final TextEditingController customAmountController =
      TextEditingController();

  bool isLoading = false;
  bool useCustomAmount = false;
  int selectedAmount = 25;

  final List<int> presetAmounts = [10, 25, 50, 100];

  final ApiService apiService = ApiService();

  @override
  void initState() {
    super.initState();
    _loadSenderName();
  }

  Future<void> _loadSenderName() async {
    final prefs = await SharedPreferences.getInstance();
    final fullName = prefs.getString("full_name") ?? "";
    if (mounted) {
      setState(() {
        senderNameController.text = fullName;
      });
    }
  }

  @override
  void dispose() {
    receiverNameController.dispose();
    receiverEmailController.dispose();
    senderNameController.dispose();
    messageController.dispose();
    customAmountController.dispose();
    super.dispose();
  }

  double get finalAmount {
    if (useCustomAmount) {
      return double.tryParse(customAmountController.text.trim()) ?? 0;
    }
    return selectedAmount.toDouble();
  }

  Future<void> buyGiftCard() async {
    if (!_formKey.currentState!.validate()) return;

    final amount = finalAmount;

    if (amount <= 0) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text("Enter valid amount")),
      );
      return;
    }

    setState(() => isLoading = true);

    try {
      final prefs = await SharedPreferences.getInstance();
      final int? userId = prefs.getInt("user_id");

      if (userId == null) {
        throw "Please login first";
      }

      final result = await ApiService.createGiftCard(
        userId: userId,
        senderName: senderNameController.text.trim(),
        receiverName: receiverNameController.text.trim(),
        receiverEmail: receiverEmailController.text.trim(),
        amount: amount.toString(),
        message: messageController.text.trim(),
      );

      if (!result["success"]) {
        throw result["message"];
      }

      final paymentUrl = result["payment_url"];

      if (paymentUrl != null && paymentUrl.toString().isNotEmpty) {
        final uri = Uri.parse(paymentUrl);

        final opened = await launchUrl(
          uri,
          mode: LaunchMode.externalApplication,
        );

        if (!opened) {
          throw "Cannot open payment page";
        }

        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text("Complete payment to activate gift card"),
          ),
        );
      } else {
        throw "Payment URL missing";
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text("Error: $e")),
      );
    } finally {
      if (mounted) setState(() => isLoading = false);
    }
  }

  Widget buildAmountChip(int amount) {
    final isSelected = !useCustomAmount && selectedAmount == amount;

    return ChoiceChip(
      label: Text("Rs $amount"),
      selected: isSelected,
      onSelected: (_) {
        setState(() {
          useCustomAmount = false;
          selectedAmount = amount;
        });
      },
      selectedColor: AppColors.primaryRed,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : AppColors.textDark,
        fontWeight: FontWeight.w600,
      ),
    );
  }

  Widget buildTextField({
    required String hint,
    required TextEditingController controller,
    int maxLines = 1,
    TextInputType keyboardType = TextInputType.text,
    String? Function(String?)? validator,
  }) {
    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      keyboardType: keyboardType,
      validator: validator,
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

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        title: const Text(
          "Buy Gift Card",
          style: TextStyle(color: Colors.white),
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              Wrap(
                spacing: 10,
                children: presetAmounts.map(buildAmountChip).toList(),
              ),

              Row(
                children: [
                  Checkbox(
                    value: useCustomAmount,
                    onChanged: (v) {
                      setState(() => useCustomAmount = v ?? false);
                    },
                  ),
                  const Text("Custom amount"),
                ],
              ),

              if (useCustomAmount)
                buildTextField(
                  hint: "Enter amount",
                  controller: customAmountController,
                  keyboardType: TextInputType.number,
                ),

              const SizedBox(height: 10),

              buildTextField(
                hint: "Receiver Name",
                controller: receiverNameController,
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 10),

              buildTextField(
                hint: "Receiver Email",
                controller: receiverEmailController,
                validator: (v) =>
                    v!.contains("@") ? null : "Invalid email",
              ),

              const SizedBox(height: 10),

              buildTextField(
                hint: "Sender Name",
                controller: senderNameController,
                validator: (v) =>
                    v!.isEmpty ? "Required" : null,
              ),

              const SizedBox(height: 10),

              buildTextField(
                hint: "Message",
                controller: messageController,
                maxLines: 3,
              ),

              const SizedBox(height: 20),

              ElevatedButton(
                onPressed: isLoading ? null : buyGiftCard,
                style: ElevatedButton.styleFrom(
                  backgroundColor: AppColors.primaryRed,
                  minimumSize: const Size(double.infinity, 50),
                ),
                child: isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text(
                        "Buy Gift Card",
                        style: TextStyle(color: Colors.white),
                      ),
              )
            ],
          ),
        ),
      ),
    );
  }
}
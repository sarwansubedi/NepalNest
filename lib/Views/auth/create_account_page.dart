import 'package:flutter/material.dart';
import 'package:nepalnest/services/auth_service.dart';
import 'package:nepalnest/Views/auth/verify_otp_page.dart';

class CreateAccountPage extends StatefulWidget {
  const CreateAccountPage({super.key});

  @override
  State<CreateAccountPage> createState() => _CreateAccountPageState();
}

class _CreateAccountPageState extends State<CreateAccountPage> {
  final GlobalKey<FormState> formKey = GlobalKey<FormState>();

  final TextEditingController nameController = TextEditingController();
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();
  final TextEditingController phoneController = TextEditingController();
  final TextEditingController addressController = TextEditingController();

  bool isContactConfirmed = false;
  bool isLoading = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  Widget buildLabel(String text) {
    return Align(
      alignment: Alignment.centerLeft,
      child: Text(
        text,
        style: TextStyle(
          fontSize: 14,
          fontWeight: FontWeight.w500,
          color: Colors.grey[700],
        ),
      ),
    );
  }

  Widget buildField({
    required TextEditingController controller,
    required String hint,
    required String validatorText,
    bool obscure = false,
    TextInputType type = TextInputType.text,
  }) {
    return TextFormField(
      controller: controller,
      obscureText: obscure,
      keyboardType: type,
      validator: (v) => v == null || v.isEmpty ? validatorText : null,
      decoration: InputDecoration(
        hintText: hint,
        border: const OutlineInputBorder(),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
      ),
    );
  }

  Future<void> createAccount() async {
    if (!formKey.currentState!.validate()) return;

    if (!isContactConfirmed) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "Please confirm your phone number and address before continuing 😊",
          ),
        ),
      );
      return;
    }

    setState(() {
      isLoading = true;
    });

    final result = await AuthService.signup(
      fullName: nameController.text.trim(),
      email: emailController.text.trim(),
      phone: phoneController.text.trim(),
      address: addressController.text.trim(),
      password: passwordController.text.trim(),
    );

    if (!mounted) return;

    setState(() {
      isLoading = false;
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(result['message'] ?? 'Something went wrong')),
    );

    if (result['success'] == true) {
      Navigator.pushReplacement(
        context,
        MaterialPageRoute(
          builder: (_) => VerifyOtpPage(
            email: emailController.text.trim(),
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Create Account"),
        backgroundColor: const Color(0xFF8B0000),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        child: Form(
          key: formKey,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              children: [
                Image.asset(
                  "images/image_signup.png",
                  height: 280,
                ),
                const SizedBox(height: 10),

                buildLabel("Full Name"),
                const SizedBox(height: 5),
                buildField(
                  controller: nameController,
                  hint: "Enter your full name",
                  validatorText: "Name required",
                ),

                const SizedBox(height: 15),

                buildLabel("Email Address"),
                const SizedBox(height: 5),
                buildField(
                  controller: emailController,
                  hint: "Enter your email",
                  validatorText: "Email required",
                  type: TextInputType.emailAddress,
                ),

                const SizedBox(height: 15),

                buildLabel("Phone Number"),
                const SizedBox(height: 5),
                buildField(
                  controller: phoneController,
                  hint: "+19812345678",
                  validatorText: "Phone number required",
                  type: TextInputType.phone,
                ),

                const SizedBox(height: 15),

                buildLabel("Address"),
                const SizedBox(height: 5),
                buildField(
                  controller: addressController,
                  hint:
                      "Sample: 2324 stree rd city, new york, 12345,united states",
                  validatorText: "Address required",
                ),

                const SizedBox(height: 15),

                buildLabel("Password"),
                const SizedBox(height: 5),
                buildField(
                  controller: passwordController,
                  hint: "Enter password",
                  validatorText: "Password required",
                  obscure: true,
                ),

                const SizedBox(height: 15),

                CheckboxListTile(
                  value: isContactConfirmed,
                  onChanged: (value) {
                    setState(() {
                      isContactConfirmed = value ?? false;
                    });
                  },
                  controlAffinity: ListTileControlAffinity.leading,
                  title: const Text(
                    "I confirm that my phone number and address are correct. "
                    "This helps NepalNest deliver your orders smoothly and without any issues.",
                    style: TextStyle(
                      fontSize: 14,
                    ),
                  ),
                ),

                const SizedBox(height: 15),

                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: isLoading ? null : createAccount,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B0000),
                      foregroundColor: Colors.white,
                    ),
                    child: isLoading
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            "Create Account",
                            style: TextStyle(fontSize: 16),
                          ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
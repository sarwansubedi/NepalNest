import 'package:flutter/material.dart';
import 'package:nepalnest/viewmodels/auth_view_model.dart';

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

  final AuthViewModel authViewModel = AuthViewModel();

  // confirmation checkbox
  bool isContactConfirmed = false;

  @override
  void dispose() {
    nameController.dispose();
    emailController.dispose();
    passwordController.dispose();
    phoneController.dispose();
    addressController.dispose();
    super.dispose();
  }

  // reusable label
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

  // reusable textfield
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

                // NAME
                buildLabel("Full Name"),
                const SizedBox(height: 5),
                buildField(
                  controller: nameController,
                  hint: "Enter your full name",
                  validatorText: "Name required",
                ),

                const SizedBox(height: 15),

                // EMAIL
                buildLabel("Email Address"),
                const SizedBox(height: 5),
                buildField(
                  controller: emailController,
                  hint: "Enter your email",
                  validatorText: "Email required",
                  type: TextInputType.emailAddress,
                ),

                const SizedBox(height: 15),

                // PHONE
                buildLabel("Phone Number"),
                const SizedBox(height: 5),
                buildField(
                  controller: phoneController,
                  hint: "+19812345678",
                  validatorText: "Phone number required",
                  type: TextInputType.phone,
                ),

                const SizedBox(height: 15),

                // ADDRESS
                buildLabel("Address"),
                const SizedBox(height: 5),
                buildField(
                  controller: addressController,
                  hint: "Sample: 2324 stree rd city, new york, 12345,united states",
                  validatorText: "Address required",
                ),

                const SizedBox(height: 15),

                // PASSWORD
                buildLabel("Password"),
                const SizedBox(height: 5),
                buildField(
                  controller: passwordController,
                  hint: "Enter password",
                  validatorText: "Password required",
                  obscure: true,
                ),

                const SizedBox(height: 15),

                // CONFIRMATION CHECKBOX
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

                // BUTTON
                SizedBox(
                  width: double.infinity,
                  height: 50,

                  child: ElevatedButton(

                    onPressed: () async {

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

                      String status = await authViewModel.signup(
                        nameController.text.trim(),
                        emailController.text.trim(),
                        passwordController.text.trim(),
                        phoneController.text.trim(),
                        addressController.text.trim(),
                      );

                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(content: Text(status)),
                      );

                      if (status.startsWith("SignUp Successful")) {
                        Navigator.pop(context);
                      }

                    },

                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFF8B0000),
                      foregroundColor: Colors.white,
                    ),

                    child: const Text(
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

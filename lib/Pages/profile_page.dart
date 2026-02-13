import 'dart:io';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../theme/app_colors.dart';
import 'cart_page.dart';
import 'orders_page.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {

  final user = FirebaseAuth.instance.currentUser;

  final nameController = TextEditingController();
  final phoneController = TextEditingController();
  final addressController = TextEditingController();

  bool editName = false;
  bool editPhone = false;
  bool editAddress = false;

  String imagePath = "";

  @override
  void initState() {
    super.initState();
    loadProfile();
    loadImage();
  }

  // LOAD PROFILE
  Future<void> loadProfile() async {

    if (user == null) return;

    final doc = await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .get();

    if (doc.exists) {

      nameController.text = doc["name"] ?? "";
      phoneController.text = doc["phone"] ?? "";
      addressController.text = doc["address"] ?? "";

      setState(() {});
    }
  }

  // SAVE PROFILE
  Future<void> saveProfile() async {

    if (user == null) return;

    await FirebaseFirestore.instance
        .collection("users")
        .doc(user!.uid)
        .update({

      "name": nameController.text,
      "phone": phoneController.text,
      "address": addressController.text,

    });

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text("Profile updated successfully"),
      ),
    );

    setState(() {
      editName = false;
      editPhone = false;
      editAddress = false;
    });

  }

  // PICK IMAGE
  Future<void> pickImage() async {

    final picker = ImagePicker();

    final image = await picker.pickImage(
      source: ImageSource.gallery,
    );

    if (image != null) {

      final prefs = await SharedPreferences.getInstance();

      await prefs.setString("profile_image", image.path);

      setState(() {
        imagePath = image.path;
      });

    }
  }

  // LOAD IMAGE
  Future<void> loadImage() async {

    final prefs = await SharedPreferences.getInstance();

    final path = prefs.getString("profile_image");

    if (path != null) {

      setState(() {
        imagePath = path;
      });
    }
  }

  // EDITABLE TEXT
  Widget buildEditableText(
      String label,
      TextEditingController controller,
      bool isEditing,
      VoidCallback onEdit,
      ) {

    return Padding(

      padding: const EdgeInsets.symmetric(vertical: 12),

      child: Row(

        children: [

          Expanded(

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                Text(
                  label,
                  style: TextStyle(
                    color: Colors.grey[600],
                    fontSize: 13,
                  ),
                ),

                const SizedBox(height: 4),

                isEditing
                    ? TextField(
                        controller: controller,
                        autofocus: true,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                        onSubmitted: (_) => saveProfile(),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                        ),
                      )
                    : Text(
                        controller.text,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

              ],

            ),

          ),

          IconButton(
            icon: Icon(
              Icons.edit,
              size: 18,
              color: AppColors.primaryRed,
            ),
            onPressed: onEdit,
          ),

        ],

      ),

    );
  }

  // OPTION TILE
  Widget buildOption(
      IconData icon,
      String title,
      VoidCallback onTap,
      ) {

    return ListTile(

      leading: CircleAvatar(
        backgroundColor: AppColors.primaryRed.withOpacity(0.1),
        child: Icon(
          icon,
          color: AppColors.primaryRed,
        ),
      ),

      title: Text(
        title,
        style: const TextStyle(
          fontWeight: FontWeight.w500,
        ),
      ),

      trailing: const Icon(Icons.arrow_forward_ios, size: 16),

      onTap: onTap,

    );
  }

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: Colors.grey[100],

      appBar: AppBar(
        title: const Text("My Profile"),
        backgroundColor: AppColors.primaryRed,
        foregroundColor: Colors.white,
        elevation: 0,
      ),

      body: SingleChildScrollView(

        child: Column(

          children: [

            // HEADER
            Container(

              width: double.infinity,

              padding: const EdgeInsets.symmetric(vertical: 20),

              color: AppColors.primaryRed,

              child: Column(

                children: [

                  Stack(

                    children: [

                      CircleAvatar(
                        radius: 50,
                        backgroundColor: Colors.white,
                        backgroundImage:
                        imagePath.isNotEmpty
                            ? FileImage(File(imagePath))
                            : null,
                        child:
                        imagePath.isEmpty
                            ? const Icon(Icons.person, size: 50)
                            : null,
                      ),

                      Positioned(
                        bottom: 0,
                        right: 0,
                        child: GestureDetector(
                          onTap: pickImage,
                          child: Container(
                            padding: const EdgeInsets.all(6),
                            decoration: const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              Icons.camera_alt,
                              size: 18,
                              color: AppColors.primaryRed,
                            ),
                          ),
                        ),
                      ),

                    ],

                  ),

                  const SizedBox(height: 10),

                  Text(
                    nameController.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                ],

              ),

            ),

            // PROFILE CARD
            Container(

              margin: const EdgeInsets.all(16),

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),

              child: Column(

                children: [

                  buildEditableText(
                    "Name",
                    nameController,
                    editName,
                        () {
                      setState(() {
                        editName = true;
                      });
                    },
                  ),

                  const Divider(),

                  buildEditableText(
                    "Phone",
                    phoneController,
                    editPhone,
                        () {
                      setState(() {
                        editPhone = true;
                      });
                    },
                  ),

                  const Divider(),

                  buildEditableText(
                    "Address",
                    addressController,
                    editAddress,
                        () {
                      setState(() {
                        editAddress = true;
                      });
                    },
                  ),

                ],

              ),

            ),

            // OPTIONS CARD
            Container(

              margin: const EdgeInsets.symmetric(horizontal: 16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(12),
              ),

              child: Column(

                children: [

                  buildOption(
                    Icons.shopping_cart,
                    "My Cart",
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const CartPage(),
                        ),
                      );
                    },
                  ),

                  const Divider(),

                  buildOption(
                    Icons.list,
                    "My Orders",
                        () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => const OrdersPage(),
                        ),
                      );
                    },
                  ),

                  const Divider(),

                  buildOption(
                    Icons.star_rate,
                    "Review NepalNest",
                        () {

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              "Thank you for supporting NepalNest ❤️"),
                        ),
                      );

                    },
                  ),

                  const Divider(),

                  buildOption(
                    Icons.support_agent,
                    "Contact Us",
                        () {

                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text(
                              "Contact us at support@nepalnest.com"),
                        ),
                      );

                    },
                  ),

                ],

              ),

            ),

            const SizedBox(height: 20),

          ],

        ),

      ),

    );

  }

}

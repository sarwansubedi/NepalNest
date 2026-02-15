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



  // =========================
  // LOAD PROFILE FROM FIREBASE
  // =========================

  Future<void> loadProfile() async {

    if (user == null) return;

    try {

      final doc = await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .get();

      if (doc.exists) {

        nameController.text = doc.data()?["name"] ?? "";
        phoneController.text = doc.data()?["phone"] ?? "";
        addressController.text = doc.data()?["address"] ?? "";

        setState(() {});

      }

    } catch (e) {

      debugPrint("Profile load error: $e");

    }

  }



  // =========================
  // SAVE PROFILE TO FIREBASE
  // =========================

  Future<void> saveProfile() async {

    if (user == null) return;

    try {

      await FirebaseFirestore.instance
          .collection("users")
          .doc(user!.uid)
          .set({

        "name": nameController.text,
        "phone": phoneController.text,
        "address": addressController.text,

      }, SetOptions(merge: true));

      setState(() {

        editName = false;
        editPhone = false;
        editAddress = false;

      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Profile updated successfully"),
        ),
      );

    } catch (e) {

      debugPrint("Save error: $e");

    }

  }



  // =========================
  // PICK PROFILE IMAGE
  // =========================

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



  // =========================
  // LOAD PROFILE IMAGE
  // =========================

  Future<void> loadImage() async {

    final prefs = await SharedPreferences.getInstance();

    final path = prefs.getString("profile_image");

    if (path != null) {

      setState(() {

        imagePath = path;

      });

    }

  }



  // =========================
  // EDITABLE TEXT FIELD
  // =========================

  Widget buildEditableField(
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
                        onSubmitted: (_) => saveProfile(),
                        decoration: const InputDecoration(
                          border: InputBorder.none,
                        ),
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      )
                    : Text(
                        controller.text.isEmpty
                            ? "Not set"
                            : controller.text,
                        style: const TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w600,
                        ),
                      ),

              ],

            ),

          ),

          IconButton(
            icon: const Icon(
              Icons.edit,
              color: AppColors.primaryRed,
              size: 18,
            ),
            onPressed: onEdit,
          ),

        ],

      ),

    );

  }



  // =========================
  // OPTION TILE
  // =========================

  Widget buildOption(
      IconData icon,
      String title,
      VoidCallback onTap,
      ) {

    return ListTile(

      leading: CircleAvatar(
        backgroundColor:
            AppColors.primaryRed.withOpacity(0.1),
        child: Icon(
          icon,
          color: AppColors.primaryRed,
        ),
      ),

      title: Text(title),

      trailing:
          const Icon(Icons.arrow_forward_ios, size: 16),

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
      ),

      body: SingleChildScrollView(

        child: Column(

          children: [

            // ================= HEADER =================

            Container(

              width: double.infinity,
              padding:
                  const EdgeInsets.symmetric(vertical: 20),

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
                                ? FileImage(
                                    File(imagePath))
                                : null,

                        child: imagePath.isEmpty
                            ? const Icon(
                                Icons.person,
                                size: 50,
                              )
                            : null,

                      ),

                      Positioned(

                        bottom: 0,
                        right: 0,

                        child: GestureDetector(

                          onTap: pickImage,

                          child: Container(

                            padding:
                                const EdgeInsets.all(6),

                            decoration:
                                const BoxDecoration(
                              color: Colors.white,
                              shape: BoxShape.circle,
                            ),

                            child: const Icon(
                              Icons.camera_alt,
                              size: 18,
                              color:
                                  AppColors.primaryRed,
                            ),

                          ),

                        ),

                      ),

                    ],

                  ),

                  const SizedBox(height: 10),

                  Text(
                    nameController.text.isEmpty
                        ? "User"
                        : nameController.text,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                ],

              ),

            ),

            // ================= PROFILE INFO =================

            Container(

              margin: const EdgeInsets.all(16),

              padding: const EdgeInsets.all(16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(12),
              ),

              child: Column(

                children: [

                  buildEditableField(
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

                  buildEditableField(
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

                  buildEditableField(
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

            // ================= OPTIONS =================

            Container(

              margin:
                  const EdgeInsets.symmetric(horizontal: 16),

              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius:
                    BorderRadius.circular(12),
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
                          builder: (_) =>
                              const CartPage(),
                        ),
                      );
                    },
                  ),

                  const Divider(),

                  buildOption(
                    Icons.receipt_long,
                    "My Orders",
                    () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) =>
                              const OrdersPage(),
                        ),
                      );
                    },
                  ),

                  const Divider(),

                  buildOption(
                    Icons.star,
                    "Review NepalNest",
                    () {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content:
                              Text("Thanks for review ❤️"),
                        ),
                      );
                    },
                  ),

                  const Divider(),

                  buildOption(
                    Icons.support_agent,
                    "Contact Us",
                    () {
                      ScaffoldMessenger.of(context)
                          .showSnackBar(
                        const SnackBar(
                          content: Text(
                              "support@nepalnest.com"),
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

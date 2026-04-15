import 'package:flutter/material.dart';
import 'package:nepalnest/models/category_model.dart';
import 'package:nepalnest/theme/app_colors.dart';

class CategoryPage extends StatelessWidget {

  final Category category;

  const CategoryPage({super.key, required this.category});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: AppColors.background,

      appBar: AppBar(

        backgroundColor: AppColors.primaryRed,

        title: Text(
          category.name,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

      ),

      body: Center(

        child: Text(
          "Products for ${category.name}",
          style: const TextStyle(
            fontSize: 18,
            color: AppColors.textDark,
          ),
        ),

      ),

    );

  }

}
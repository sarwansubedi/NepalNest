import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nepalnest/services/api_service.dart';
import 'package:nepalnest/models/category_model.dart';
import 'package:nepalnest/models/product_model.dart';
import 'package:nepalnest/pages/product_detail_page.dart';
import 'package:nepalnest/theme/app_colors.dart';

class HomePage extends StatelessWidget {

  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: AppColors.background,

      appBar: AppBar(

        backgroundColor: AppColors.primaryRed,

        title: const Text(
          "NepalNest",
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),

      ),

      body: SingleChildScrollView(

        child: Column(

          crossAxisAlignment: CrossAxisAlignment.start,

          children: [

            // ================= CATEGORIES TITLE =================

            const Padding(

              padding: EdgeInsets.all(16),

              child: Text(

                "Categories",

                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),

              ),

            ),

            // ================= CATEGORIES LIST =================

            FutureBuilder<List<Category>>(

              future: ApiService.fetchCategories(),

              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {

                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child:
                          CircularProgressIndicator(),
                    ),
                  );

                }

                if (snapshot.hasError) {

                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child:
                        Text("Error loading categories"),
                  );

                }

                final categories =
                    snapshot.data ?? [];

                return SizedBox(

                  height: 110,

                  child: ListView.builder(

                    scrollDirection:
                        Axis.horizontal,

                    itemCount:
                        categories.length,

                    itemBuilder:
                        (context, index) {

                      final category =
                          categories[index];

                      return Padding(

                        padding:
                            const EdgeInsets.symmetric(
                                horizontal: 10),

                        child: Column(

                          children: [

                            CircleAvatar(

                              radius: 34,

                              backgroundColor:
                                  Colors.white,

                              child: ClipOval(

                                child:
                                    CachedNetworkImage(

                                  imageUrl:
                                      category.image,

                                  width: 68,
                                  height: 68,

                                  fit: BoxFit.cover,

                                  placeholder:
                                      (context, url) {

                                    return const
                                        CircularProgressIndicator(
                                      strokeWidth: 2,
                                    );

                                  },

                                  errorWidget:
                                      (context, url,
                                          error) {

                                    return const Icon(
                                      Icons.image_not_supported,
                                    );

                                  },

                                ),

                              ),

                            ),

                            const SizedBox(
                                height: 6),

                            SizedBox(

                              width: 70,

                              child: Text(

                                category.name,

                                textAlign:
                                    TextAlign.center,

                                maxLines: 2,

                                overflow:
                                    TextOverflow.ellipsis,

                                style:
                                    const TextStyle(
                                  fontSize: 12,
                                  fontWeight:
                                      FontWeight.w500,
                                  color: AppColors
                                      .textDark,
                                ),

                              ),

                            ),

                          ],

                        ),

                      );

                    },

                  ),

                );

              },

            ),

            const SizedBox(height: 10),

            // ================= PRODUCTS TITLE =================

            const Padding(

              padding: EdgeInsets.all(16),

              child: Text(

                "Products",

                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                  color: AppColors.textDark,
                ),

              ),

            ),

            // ================= PRODUCTS LIST =================

            FutureBuilder<List<Product>>(

              future: ApiService.fetchProducts(),

              builder: (context, snapshot) {

                if (snapshot.connectionState ==
                    ConnectionState.waiting) {

                  return const Center(
                    child: Padding(
                      padding: EdgeInsets.all(20),
                      child:
                          CircularProgressIndicator(),
                    ),
                  );

                }

                if (snapshot.hasError) {

                  return const Padding(
                    padding: EdgeInsets.all(16),
                    child:
                        Text("Error loading products"),
                  );

                }

                final products =
                    snapshot.data ?? [];

                return ListView.builder(

                  shrinkWrap: true,

                  physics:
                      const NeverScrollableScrollPhysics(),

                  itemCount:
                      products.length,

                  itemBuilder:
                      (context, index) {

                    final product =
                        products[index];

                    return GestureDetector(

                      onTap: () {

                        Navigator.push(

                          context,

                          MaterialPageRoute(

                            builder: (_) =>
                                ProductDetailPage(
                                    product:
                                        product),

                          ),

                        );

                      },

                      child: Card(

                        margin:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),

                        elevation: 3,

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(
                                  12),
                        ),

                        child: Column(

                          crossAxisAlignment:
                              CrossAxisAlignment
                                  .start,

                          children: [

                            ClipRRect(

                              borderRadius:
                                  const BorderRadius.vertical(
                                top: Radius.circular(
                                    12),
                              ),

                              child:
                                  CachedNetworkImage(

                                imageUrl:
                                    product.image,

                                height: 180,

                                width:
                                    double.infinity,

                                fit: BoxFit.cover,

                                placeholder:
                                    (context, url) {

                                  return const SizedBox(
                                    height: 180,
                                    child: Center(
                                      child:
                                          CircularProgressIndicator(),
                                    ),
                                  );

                                },

                                errorWidget:
                                    (context, url,
                                        error) {

                                  return const SizedBox(
                                    height: 180,
                                    child: Icon(
                                      Icons
                                          .broken_image,
                                    ),
                                  );

                                },

                              ),

                            ),

                            Padding(

                              padding:
                                  const EdgeInsets
                                      .all(12),

                              child: Column(

                                crossAxisAlignment:
                                    CrossAxisAlignment
                                        .start,

                                children: [

                                  Text(

                                    product.name,

                                    style:
                                        const TextStyle(
                                      fontSize: 15,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      color: AppColors
                                          .textDark,
                                    ),

                                  ),

                                  const SizedBox(
                                      height: 4),

                                  Text(

                                    "Rs ${product.price}",

                                    style:
                                        const TextStyle(
                                      fontSize: 14,
                                      fontWeight:
                                          FontWeight
                                              .bold,
                                      color: AppColors
                                          .accentGreen,
                                    ),

                                  ),

                                ],

                              ),

                            ),

                          ],

                        ),

                      ),

                    );

                  },

                );

              },

            ),

            const SizedBox(height: 20),

          ],

        ),

      ),

    );

  }

}

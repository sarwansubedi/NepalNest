import 'package:flutter/material.dart';
import 'package:nepalnest/models/product_model.dart';
import 'package:nepalnest/services/cart_service.dart';
import 'package:nepalnest/theme/app_colors.dart';

class ProductDetailPage extends StatelessWidget {

  final Product product;

  const ProductDetailPage({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {

    return Scaffold(

      backgroundColor: AppColors.background,

      appBar: AppBar(

        backgroundColor: AppColors.primaryRed,

        title: Text(
          product.name,
          style: const TextStyle(
            color: AppColors.white,
          ),
        ),

      ),

      body: Column(

        children: [

          // PRODUCT IMAGE
          Image.network(

            product.image, // FIXED HERE

            height: 260,

            width: double.infinity,

            fit: BoxFit.cover,

            loadingBuilder:
                (context, child, progress) {

              if (progress == null)
                return child;

              return const SizedBox(
                height: 260,
                child: Center(
                  child:
                      CircularProgressIndicator(),
                ),
              );

            },

            errorBuilder:
                (context, error, stackTrace) {

              return Container(

                height: 260,

                color: Colors.grey[200],

                child: const Center(
                  child: Icon(
                    Icons.broken_image,
                    size: 50,
                    color: Colors.grey,
                  ),
                ),

              );

            },

          ),

          Expanded(

            child: Padding(

              padding:
                  const EdgeInsets.all(16),

              child: Column(

                crossAxisAlignment:
                    CrossAxisAlignment.start,

                children: [

                  // NAME
                  Text(

                    product.name,

                    style:
                        const TextStyle(
                      fontSize: 20,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          AppColors.textDark,
                    ),

                  ),

                  const SizedBox(
                      height: 8),

                  // PRICE
                  Text(

                    "Rs ${product.price}",

                    style:
                        const TextStyle(
                      fontSize: 18,
                      fontWeight:
                          FontWeight.bold,
                      color:
                          AppColors.accentGreen,
                    ),

                  ),

                  const SizedBox(
                      height: 16),

                  // DETAILS
                  Text(

                    product.details,

                    style:
                        const TextStyle(
                      fontSize: 14,
                      color:
                          AppColors.textGray,
                      height: 1.5,
                    ),

                  ),

                  const Spacer(),

                  // ADD TO CART BUTTON
                  SizedBox(

                    width: double.infinity,

                    height: 50,

                    child:
                        ElevatedButton(

                      style:
                          ElevatedButton
                              .styleFrom(

                        backgroundColor:
                            AppColors
                                .primaryRed,

                        shape:
                            RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius
                                  .circular(
                                      10),
                        ),

                      ),

                      onPressed: () {

                        CartService
                            .addToCart(
                                product);

                        ScaffoldMessenger.of(
                                context)
                            .showSnackBar(

                          SnackBar(
                            content: Text(
                              "${product.name} added to cart",
                            ),
                          ),

                        );

                      },

                      child:
                          const Text(

                        "Add to Cart",

                        style:
                            TextStyle(
                          fontSize: 16,
                          color: AppColors
                              .white,
                          fontWeight:
                              FontWeight
                                  .bold,
                        ),

                      ),

                    ),

                  ),

                ],

              ),

            ),

          ),

        ],

      ),

    );

  }

}

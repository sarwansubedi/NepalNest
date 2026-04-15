import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:nepalnest/models/product_model.dart';
import 'package:nepalnest/theme/app_colors.dart';

class ProductCard extends StatelessWidget {

  final Product product;

  const ProductCard({
    super.key,
    required this.product,
  });

  @override
  Widget build(BuildContext context) {

    return Card(

      elevation: 4,

      margin: const EdgeInsets.symmetric(
        horizontal: 16,
        vertical: 10,
      ),

      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),

      clipBehavior: Clip.antiAlias,

      child: Column(

        crossAxisAlignment: CrossAxisAlignment.start,

        children: [

          // ================= PRODUCT IMAGE =================

          SizedBox(

            height: 200,
            width: double.infinity,

            child: product.image.isNotEmpty

                ? CachedNetworkImage(

                    imageUrl: product.image,

                    fit: BoxFit.cover,

                    placeholder: (context, url) {

                      return const Center(
                        child: CircularProgressIndicator(),
                      );

                    },

                    errorWidget: (context, url, error) {

                      return Container(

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

                  )

                : Container(

                    color: Colors.grey[200],

                    child: const Center(
                      child: Icon(
                        Icons.image,
                        size: 50,
                        color: Colors.grey,
                      ),
                    ),

                  ),

          ),

          // ================= PRODUCT DETAILS =================

          Padding(

            padding: const EdgeInsets.all(14),

            child: Column(

              crossAxisAlignment: CrossAxisAlignment.start,

              children: [

                // PRODUCT NAME
                Text(

                  product.name,

                  style: const TextStyle(
                    fontSize: 17,
                    fontWeight: FontWeight.bold,
                    color: AppColors.textDark,
                  ),

                ),

                const SizedBox(height: 6),

                // PRODUCT DETAILS
                Text(

                  product.description,

                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,

                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textGray,
                  ),

                ),

                const SizedBox(height: 12),

                // PRICE + BUTTON
                Row(

                  mainAxisAlignment:
                      MainAxisAlignment.spaceBetween,

                  children: [

                    Text(

                      "\$ ${product.price.toStringAsFixed(2)}",

                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: AppColors.primaryRed,
                      ),

                    ),

                    ElevatedButton(

                      style: ElevatedButton.styleFrom(

                        backgroundColor:
                            AppColors.accentGreen,

                        padding:
                            const EdgeInsets.symmetric(
                          horizontal: 16,
                          vertical: 8,
                        ),

                        shape: RoundedRectangleBorder(
                          borderRadius:
                              BorderRadius.circular(8),
                        ),

                      ),

                      onPressed: () {

                        ScaffoldMessenger.of(context)
                            .showSnackBar(

                          SnackBar(
                            content: Text(
                              "${product.name} added to cart",
                            ),
                          ),

                        );

                      },

                      child: const Text(

                        "Add to Cart",

                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),

                      ),

                    ),

                  ],

                ),

              ],

            ),

          ),

        ],

      ),

    );

  }

}

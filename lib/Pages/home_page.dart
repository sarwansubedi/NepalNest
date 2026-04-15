import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:nepalnest/Pages/chat_page.dart';

import '../models/category_model.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../theme/app_colors.dart';
import 'product_detail_page.dart';



class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  late Future<List<Category>> _categoriesFuture;
  late Future<List<Product>> _productsFuture;

  final TextEditingController _searchController = TextEditingController();

  Set<int> wishlistIds = {};
  String searchQuery = '';

  final List<String> collections = const [
    'Dhaka Collection',
    'Buddhist Art',
    'Handmade Jewelry',
    'Nepali Home Decor',
  ];

  @override
  void initState() {
    super.initState();
    _categoriesFuture = ApiService.fetchCategories();
    _productsFuture = ApiService.fetchProducts();
    _loadWishlist();
  }

  Future<void> _refreshHome() async {
    await _loadWishlist();

    setState(() {
      _categoriesFuture = ApiService.fetchCategories();
      _productsFuture = ApiService.fetchProducts();
    });
  }

  Future<void> _loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('wishlist_ids') ?? [];

    setState(() {
      wishlistIds = saved.map(int.parse).toSet();
    });
  }

  Future<void> _toggleWishlist(int productId) async {
    final prefs = await SharedPreferences.getInstance();

    setState(() {
      if (wishlistIds.contains(productId)) {
        wishlistIds.remove(productId);
      } else {
        wishlistIds.add(productId);
      }
    });

    await prefs.setStringList(
      'wishlist_ids',
      wishlistIds.map((e) => e.toString()).toList(),
    );
  }

  Future<void> _addToCart(Product product) async {
    final result = await ApiService.addToCart(
      productId: product.id,
      quantity: 1,
    );

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(result['message'] ?? 'Something went wrong'),
        backgroundColor:
            result['success'] == true ? Colors.green : Colors.red,
      ),
    );
  }

  List<Product> _applySearch(List<Product> products) {
    if (searchQuery.trim().isEmpty) return products;

    final q = searchQuery.toLowerCase();

    return products.where((product) {
      final name = product.name.toLowerCase();
      final categoryName = product.categoryName.toLowerCase();
      final description = product.description.toLowerCase();

      return name.contains(q) ||
          categoryName.contains(q) ||
          description.contains(q);
    }).toList();
  }

  List<Product> _filterCollectionProducts(
    List<Product> products,
    String collectionName,
  ) {
    final query = collectionName.toLowerCase();

    return products.where((product) {
      final name = product.name.toLowerCase();
      final description = product.description.toLowerCase();
      final categoryName = product.categoryName.toLowerCase();

      if (query.contains('dhaka')) {
        return name.contains('dhaka') ||
            description.contains('dhaka') ||
            categoryName.contains('dhaka');
      }

      if (query.contains('buddhist')) {
        return name.contains('buddhist') ||
            description.contains('buddhist') ||
            categoryName.contains('buddhist') ||
            name.contains('buddha') ||
            description.contains('buddha');
      }

      if (query.contains('jewelry') || query.contains('jewellery')) {
        return name.contains('jewelry') ||
            name.contains('jewellery') ||
            description.contains('jewelry') ||
            description.contains('jewellery') ||
            categoryName.contains('jewelry') ||
            categoryName.contains('jewellery');
      }

      if (query.contains('decor')) {
        return name.contains('decor') ||
            description.contains('decor') ||
            categoryName.contains('decor') ||
            name.contains('home') ||
            description.contains('home');
      }

      return false;
    }).toList();
  }

  List<Product> _getTopRatedProducts(List<Product> products) {
    final sorted = List<Product>.from(products);
    sorted.sort((a, b) => b.averageRating.compareTo(a.averageRating));
    return sorted.take(6).toList();
  }

  Color _getStockColor(Product product) {
    if (!product.isInStock) return Colors.red;
    if (product.stockQuantity <= product.lowStockThreshold) {
      return Colors.orange;
    }
    return AppColors.accentGreen;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      floatingActionButton: FloatingActionButton(
  backgroundColor: AppColors.primaryRed,
  onPressed: () {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ChatPage(),
      ),
    );
  },
  child: const Icon(Icons.chat, color: Colors.white),
),
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        elevation: 0,
        title: const Text(
          'NepalNest',
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        actions: [
          IconButton(
            onPressed: () async {
              final products = await _productsFuture;
              if (!mounted) return;

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => WishlistPage(
                    products: products,
                    wishlistIds: wishlistIds,
                    onToggleWishlist: _toggleWishlist,
                    onAddToCart: _addToCart,
                    getStockColor: _getStockColor,
                  ),
                ),
              ).then((_) => _refreshHome());
            },
            icon: const Icon(
              Icons.favorite_border,
              color: AppColors.white,
            ),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _refreshHome,
        child: ListView(
          children: [
            _buildSearchBar(),
            _buildSectionTitle('Categories'),
            _buildCategories(),
            _buildSectionTitle('Cultural Collections'),
            _buildCollections(),
            _buildSectionTitle('🔥 Top Rated Products'),
            _buildTopRatedProducts(),
            _buildSectionTitle('Featured Products'),
            _buildProducts(),
          ],
        ),
      ),
    );
  }

  Widget _buildSearchBar() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            searchQuery = value;
          });
        },
        decoration: InputDecoration(
          hintText: 'Search products...',
          prefixIcon: const Icon(Icons.search),
          filled: true,
          fillColor: AppColors.white,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(14),
            borderSide: BorderSide.none,
          ),
        ),
      ),
    );
  }

  Widget _buildSectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 10),
      child: Text(
        title,
        style: const TextStyle(
          fontSize: 18,
          fontWeight: FontWeight.bold,
          color: AppColors.textDark,
        ),
      ),
    );
  }

  Widget _buildCategories() {
    return FutureBuilder<List<Category>>(
      future: _categoriesFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 120,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const SizedBox(
            height: 120,
            child: Center(child: Text('Failed to load categories')),
          );
        }

        final categories = snapshot.data ?? [];

        return SizedBox(
          height: 120,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemBuilder: (context, index) {
              final category = categories[index];

              return GestureDetector(
                onTap: () async {
                  final products = await _productsFuture;
                  if (!mounted) return;

                  final filtered =
                      products.where((p) => p.category == category.id).toList();

                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductListPage(
                        title: category.name,
                        products: filtered,
                        wishlistIds: wishlistIds,
                        onToggleWishlist: _toggleWishlist,
                        onAddToCart: _addToCart,
                        getStockColor: _getStockColor,
                      ),
                    ),
                  ).then((_) => _refreshHome());
                },
                child: Container(
                  width: 90,
                  margin: const EdgeInsets.symmetric(horizontal: 4),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 34,
                        backgroundColor: AppColors.white,
                        backgroundImage: category.image.isNotEmpty
                            ? NetworkImage(category.image)
                            : null,
                        child: category.image.isEmpty
                            ? const Icon(
                                Icons.category,
                                color: AppColors.primaryRed,
                                size: 30,
                              )
                            : null,
                      ),
                      const SizedBox(height: 8),
                      Text(
                        category.name,
                        textAlign: TextAlign.center,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontSize: 12,
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildCollections() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: GridView.builder(
        itemCount: collections.length,
        shrinkWrap: true,
        physics: const NeverScrollableScrollPhysics(),
        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: 2,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: 1.45,
        ),
        itemBuilder: (context, index) {
          final collection = collections[index];

          return GestureDetector(
            onTap: () async {
              final products = await _productsFuture;
              if (!mounted) return;

              final filtered = _filterCollectionProducts(products, collection);

              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => ProductListPage(
                    title: collection,
                    products: filtered,
                    wishlistIds: wishlistIds,
                    onToggleWishlist: _toggleWishlist,
                    onAddToCart: _addToCart,
                    getStockColor: _getStockColor,
                  ),
                ),
              ).then((_) => _refreshHome());
            },
            child: Container(
              decoration: BoxDecoration(
                color: AppColors.primaryRed.withOpacity(0.08),
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: AppColors.primaryRed.withOpacity(0.15),
                ),
              ),
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(12),
                  child: Text(
                    collection,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontSize: 14,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textDark,
                    ),
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTopRatedProducts() {
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const SizedBox(
            height: 250,
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const SizedBox(
            height: 100,
            child: Center(child: Text('Failed to load top rated products')),
          );
        }

        final products = _getTopRatedProducts(snapshot.data ?? []);

        if (products.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(16),
            child: Text("No top rated products yet"),
          );
        }

        return SizedBox(
          height: 250,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 12),
            itemCount: products.length,
            itemBuilder: (context, index) {
              final product = products[index];

              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  ).then((_) => _refreshHome());
                },
                child: Container(
                  width: 170,
                  margin: const EdgeInsets.symmetric(horizontal: 6),
                  decoration: BoxDecoration(
                    color: AppColors.white,
                    borderRadius: BorderRadius.circular(16),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.06),
                        blurRadius: 8,
                        offset: const Offset(0, 3),
                      ),
                    ],
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: const BorderRadius.vertical(
                            top: Radius.circular(16),
                          ),
                          child: product.image.isNotEmpty
                              ? Image.network(
                                  product.image,
                                  width: double.infinity,
                                  fit: BoxFit.cover,
                                  errorBuilder: (_, __, ___) => Container(
                                    color: Colors.grey.shade200,
                                    child: const Center(
                                      child: Icon(Icons.broken_image),
                                    ),
                                  ),
                                )
                              : Container(
                                  width: double.infinity,
                                  color: Colors.grey.shade200,
                                  child: const Center(
                                    child: Icon(Icons.image),
                                  ),
                                ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              product.name,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                color: AppColors.textDark,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              '\$ ${product.price.toStringAsFixed(2)}',
                              style: const TextStyle(
                                color: AppColors.accentGreen,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Row(
                              children: [
                                const Icon(
                                  Icons.star,
                                  color: Colors.amber,
                                  size: 16,
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  product.averageRating.toStringAsFixed(1),
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Text(
                                  '(${product.reviewCount})',
                                  style: const TextStyle(
                                    color: AppColors.textGray,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              );
            },
          ),
        );
      },
    );
  }

  Widget _buildProducts() {
    return FutureBuilder<List<Product>>(
      future: _productsFuture,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: CircularProgressIndicator()),
          );
        }

        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: Text('Failed to load products')),
          );
        }

        final allProducts = snapshot.data ?? [];
        final products = _applySearch(allProducts);

        if (products.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(child: Text('No products found')),
          );
        }

        return Padding(
          padding: const EdgeInsets.all(16),
          child: GridView.builder(
            itemCount: products.length,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 2,
              mainAxisSpacing: 14,
              crossAxisSpacing: 14,
              childAspectRatio: 0.72,
            ),
            itemBuilder: (context, index) {
              final product = products[index];

              return HomeProductCard(
                product: product,
                isWishlisted: wishlistIds.contains(product.id),
                onToggleWishlist: () => _toggleWishlist(product.id),
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (_) => ProductDetailPage(product: product),
                    ),
                  ).then((_) => _refreshHome());
                },
                onAddToCart: () => _addToCart(product),
                getStockColor: _getStockColor,
              );
            },
          ),
        );
      },
    );
  }
}

class HomeProductCard extends StatelessWidget {
  final Product product;
  final bool isWishlisted;
  final VoidCallback onToggleWishlist;
  final VoidCallback onTap;
  final VoidCallback onAddToCart;
  final Color Function(Product) getStockColor;

  const HomeProductCard({
    super.key,
    required this.product,
    required this.isWishlisted,
    required this.onToggleWishlist,
    required this.onTap,
    required this.onAddToCart,
    required this.getStockColor,
  });

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        decoration: BoxDecoration(
          color: AppColors.white,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withOpacity(0.06),
              blurRadius: 8,
              offset: const Offset(0, 3),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                      top: Radius.circular(16),
                    ),
                    child: product.image.isNotEmpty
                        ? Image.network(
                            product.image,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, __, ___) => Container(
                              color: Colors.grey.shade200,
                              child: const Center(
                                child: Icon(Icons.broken_image),
                              ),
                            ),
                          )
                        : Container(
                            width: double.infinity,
                            color: Colors.grey.shade200,
                            child: const Center(
                              child: Icon(Icons.image, size: 40),
                            ),
                          ),
                  ),
                  Positioned(
                    top: 8,
                    right: 8,
                    child: GestureDetector(
                      onTap: onToggleWishlist,
                      child: Container(
                        padding: const EdgeInsets.all(7),
                        decoration: BoxDecoration(
                          color: AppColors.white,
                          borderRadius: BorderRadius.circular(40),
                        ),
                        child: Icon(
                          isWishlisted ? Icons.favorite : Icons.favorite_border,
                          color:
                              isWishlisted ? Colors.red : AppColors.textDark,
                          size: 20,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(10, 10, 10, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: AppColors.textDark,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    '\$ ${product.price.toStringAsFixed(2)}',
                    style: const TextStyle(
                      color: AppColors.accentGreen,
                      fontWeight: FontWeight.bold,
                      fontSize: 14,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    product.stockStatus,
                    style: TextStyle(
                      color: getStockColor(product),
                      fontWeight: FontWeight.w600,
                      fontSize: 11,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      const Icon(Icons.star, color: Colors.amber, size: 16),
                      const SizedBox(width: 4),
                      Text(
                        product.averageRating.toStringAsFixed(1),
                        style: const TextStyle(
                          color: AppColors.textDark,
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Text(
                        '(${product.reviewCount})',
                        style: const TextStyle(
                          color: AppColors.textGray,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: product.isInStock ? onAddToCart : null,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: AppColors.primaryRed,
                        foregroundColor: AppColors.white,
                        disabledBackgroundColor: Colors.grey.shade400,
                        padding: const EdgeInsets.symmetric(vertical: 10),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(10),
                        ),
                        elevation: 0,
                      ),
                      child: const Text(
                        'Add to Cart',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class ProductListPage extends StatelessWidget {
  final String title;
  final List<Product> products;
  final Set<int> wishlistIds;
  final Future<void> Function(int) onToggleWishlist;
  final Future<void> Function(Product) onAddToCart;
  final Color Function(Product) getStockColor;

  const ProductListPage({
    super.key,
    required this.title,
    required this.products,
    required this.wishlistIds,
    required this.onToggleWishlist,
    required this.onAddToCart,
    required this.getStockColor,
  });

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        title: Text(
          title,
          style: const TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: products.isEmpty
          ? const Center(
              child: Text(
                'No products found',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : GridView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: products.length,
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                mainAxisSpacing: 14,
                crossAxisSpacing: 14,
                childAspectRatio: 0.72,
              ),
              itemBuilder: (context, index) {
                final product = products[index];

                return HomeProductCard(
                  product: product,
                  isWishlisted: wishlistIds.contains(product.id),
                  onToggleWishlist: () => onToggleWishlist(product.id),
                  getStockColor: getStockColor,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => ProductDetailPage(product: product),
                      ),
                    );
                  },
                  onAddToCart: () => onAddToCart(product),
                );
              },
            ),
    );
  }
}

class WishlistPage extends StatelessWidget {
  final List<Product> products;
  final Set<int> wishlistIds;
  final Future<void> Function(int) onToggleWishlist;
  final Future<void> Function(Product) onAddToCart;
  final Color Function(Product) getStockColor;

  const WishlistPage({
    super.key,
    required this.products,
    required this.wishlistIds,
    required this.onToggleWishlist,
    required this.onAddToCart,
    required this.getStockColor,
  });

  @override
  Widget build(BuildContext context) {
    final wishlistProducts =
        products.where((p) => wishlistIds.contains(p.id)).toList();

    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.primaryRed,
        title: const Text(
          'Wishlist',
          style: TextStyle(
            color: AppColors.white,
            fontWeight: FontWeight.bold,
          ),
        ),
        iconTheme: const IconThemeData(color: AppColors.white),
      ),
      body: wishlistProducts.isEmpty
          ? const Center(
              child: Text(
                'Your wishlist is empty',
                style: TextStyle(
                  color: AppColors.textDark,
                  fontWeight: FontWeight.w600,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(16),
              itemCount: wishlistProducts.length,
              itemBuilder: (context, index) {
                final product = wishlistProducts[index];

                return Card(
                  margin: const EdgeInsets.only(bottom: 12),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                  child: ListTile(
                    onTap: () {
                      Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => ProductDetailPage(product: product),
                        ),
                      );
                    },
                    leading: product.image.isNotEmpty
                        ? ClipRRect(
                            borderRadius: BorderRadius.circular(10),
                            child: Image.network(
                              product.image,
                              width: 56,
                              height: 56,
                              fit: BoxFit.cover,
                              errorBuilder: (_, __, ___) =>
                                  const Icon(Icons.broken_image),
                            ),
                          )
                        : const Icon(Icons.image),
                    title: Text(
                      product.name,
                      style: const TextStyle(fontWeight: FontWeight.bold),
                    ),
                    subtitle: Text(product.stockStatus),
                    trailing: Wrap(
                      spacing: 4,
                      children: [
                        IconButton(
                          onPressed: product.isInStock
                              ? () => onAddToCart(product)
                              : null,
                          icon: const Icon(Icons.shopping_cart_outlined),
                        ),
                        IconButton(
                          onPressed: () => onToggleWishlist(product.id),
                          icon: const Icon(Icons.favorite, color: Colors.red),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}
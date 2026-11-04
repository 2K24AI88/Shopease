import 'dart:async';

import 'package:flutter/material.dart';

import '../data/sample_products.dart';
import '../models/product.dart';
import '../services/auth_service.dart';
import '../utils/app_navigation.dart';
import '../utils/app_theme.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/category_card.dart';
import '../widgets/product_card.dart';
import '../widgets/section_header.dart';
import 'products_screen.dart';

/// Data for one promotional banner.
class _BannerData {
  const _BannerData({
    required this.tag,
    required this.title,
    required this.subtitle,
    required this.colors,
    required this.icon,
    required this.category,
  });

  final String tag;
  final String title;
  final String subtitle;
  final List<Color> colors;
  final IconData icon;
  final ProductCategory category;
}

/// The home tab: greeting, search, banners, categories, featured and popular
/// products.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  static const List<_BannerData> _banners = [
    _BannerData(
      tag: 'SUMMER SALE',
      title: 'Up to 20% off\nFashion',
      subtitle: 'New styles for every day',
      colors: [Color(0xFFFF7A1A), Color(0xFFFF9F4D)],
      icon: Icons.checkroom_rounded,
      category: ProductCategory.fashion,
    ),
    _BannerData(
      tag: 'NEW ARRIVALS',
      title: 'Latest\nElectronics',
      subtitle: 'Phones, laptops and audio',
      colors: [Color(0xFF1C3A63), Color(0xFF3B6EF5)],
      icon: Icons.devices_other_rounded,
      category: ProductCategory.electronics,
    ),
    _BannerData(
      tag: 'GLOW UP',
      title: 'Beauty\nEssentials',
      subtitle: 'Skincare, makeup and perfumes',
      colors: [Color(0xFF7B3FE4), Color(0xFFE6498A)],
      icon: Icons.spa_rounded,
      category: ProductCategory.beauty,
    ),
  ];

  final TextEditingController _searchController = TextEditingController();
  final PageController _bannerController = PageController(
    viewportFraction: 0.92,
  );
  Timer? _bannerTimer;
  int _bannerIndex = 0;

  @override
  void initState() {
    super.initState();
    // Slide to the next banner every 4 seconds.
    _bannerTimer = Timer.periodic(const Duration(seconds: 4), (timer) {
      if (!_bannerController.hasClients) return;
      final int next = (_bannerIndex + 1) % _banners.length;
      _bannerController.animateToPage(
        next,
        duration: const Duration(milliseconds: 500),
        curve: Curves.easeInOut,
      );
    });
  }

  @override
  void dispose() {
    _bannerTimer?.cancel();
    _bannerController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  void _search(String text) {
    FocusScope.of(context).unfocus();
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductsScreen(
          title: 'Search results',
          initialQuery: text.trim(),
        ),
      ),
    );
    _searchController.clear();
  }

  void _openCategory(ProductCategory category) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductsScreen(
          title: category.label,
          initialCategory: category,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> featured = featuredProducts;
    final List<Product> popular = popularProducts;
    // The home page shows 8 of them; "See all" opens the full list.
    final List<Product> popularPreview = popular.take(8).toList();

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 24),
          children: [
            // ---- Greeting and cart ----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 12, 8, 0),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Hello, ${AuthService.instance.currentUser?.firstName ?? 'there'}',
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.textMuted,
                          ),
                        ),
                        const SizedBox(height: 2),
                        const Text(
                          "Let's go shopping",
                          style: TextStyle(
                            fontSize: 26,
                            fontWeight: FontWeight.w900,
                            color: AppColors.navy,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const CartIconButton(),
                ],
              ),
            ),

            // ---- Search ----
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 0),
              child: TextField(
                controller: _searchController,
                textInputAction: TextInputAction.search,
                onSubmitted: _search,
                decoration: appInputDecoration(
                  hint: 'Search products, brands...',
                  icon: Icons.search_rounded,
                  suffix: IconButton(
                    tooltip: 'Search',
                    icon: const Icon(
                      Icons.arrow_forward_rounded,
                      color: AppColors.orange,
                    ),
                    onPressed: () => _search(_searchController.text),
                  ),
                ),
              ),
            ),

            // ---- Promotional banners ----
            const SizedBox(height: 20),
            SizedBox(
              height: 196,
              child: PageView.builder(
                controller: _bannerController,
                itemCount: _banners.length,
                onPageChanged: (index) => setState(() => _bannerIndex = index),
                itemBuilder: (context, index) {
                  final _BannerData banner = _banners[index];
                  return _BannerCard(
                    data: banner,
                    onShopNow: () => _openCategory(banner.category),
                  );
                },
              ),
            ),
            const SizedBox(height: 12),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                for (int i = 0; i < _banners.length; i++)
                  AnimatedContainer(
                    duration: const Duration(milliseconds: 250),
                    margin: const EdgeInsets.symmetric(horizontal: 3),
                    width: i == _bannerIndex ? 22 : 7,
                    height: 7,
                    decoration: BoxDecoration(
                      color: i == _bannerIndex
                          ? AppColors.orange
                          : AppColors.border,
                      borderRadius: BorderRadius.circular(4),
                    ),
                  ),
              ],
            ),

            // ---- Categories ----
            SectionHeader(
              title: 'Categories',
              onSeeAll: () => currentTab.value = AppTab.categories,
            ),
            SizedBox(
              height: 112,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: ProductCategory.values.length,
                separatorBuilder: (context, index) => const SizedBox(width: 8),
                itemBuilder: (context, index) {
                  final ProductCategory category = ProductCategory.values[index];
                  return CategoryCard(
                    category: category,
                    onTap: () => _openCategory(category),
                  );
                },
              ),
            ),

            // ---- Featured products ----
            SectionHeader(
              title: 'Featured',
              onSeeAll: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProductsScreen(
                    title: 'Featured',
                    source: featured,
                  ),
                ),
              ),
            ),
            SizedBox(
              height: 268,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: featured.length,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) => SizedBox(
                  width: 170,
                  child: ProductCard(
                    product: featured[index],
                    heroPrefix: 'featured',
                  ),
                ),
              ),
            ),

            // ---- Popular products ----
            SectionHeader(
              title: 'Popular right now',
              onSeeAll: () => Navigator.of(context).push(
                MaterialPageRoute(
                  builder: (_) => ProductsScreen(
                    title: 'Popular',
                    source: popular,
                  ),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: GridView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: popularPreview.length,
                gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: 2,
                  crossAxisSpacing: 14,
                  mainAxisSpacing: 14,
                  childAspectRatio: 0.62,
                ),
                itemBuilder: (context, index) => ProductCard(
                  product: popularPreview[index],
                  heroPrefix: 'popular',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _BannerCard extends StatelessWidget {
  const _BannerCard({required this.data, required this.onShopNow});

  final _BannerData data;
  final VoidCallback onShopNow;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 6),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(24),
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: data.colors,
        ),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(24),
        child: Stack(
          children: [
            Positioned(
              right: -14,
              bottom: -14,
              child: Icon(
                data.icon,
                size: 150,
                color: Colors.white.withValues(alpha: 0.16),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.2),
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      data.tag,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 0.8,
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    data.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      height: 1.15,
                      fontWeight: FontWeight.w900,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    data.subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: Colors.white.withValues(alpha: 0.85),
                      fontSize: 13,
                    ),
                  ),
                  const Spacer(),
                  ElevatedButton(
                    onPressed: onShopNow,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.white,
                      foregroundColor: AppColors.navy,
                      minimumSize: const Size(0, 36),
                      padding: const EdgeInsets.symmetric(horizontal: 18),
                      textStyle: const TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    child: const Text('Shop now'),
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

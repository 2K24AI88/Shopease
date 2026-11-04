import 'package:flutter/material.dart';

import '../data/sample_products.dart';
import '../models/product.dart';
import '../utils/app_theme.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/product_card.dart';

/// The ways the product list can be sorted.
enum SortOption {
  recommended('Recommended'),
  priceLowHigh('Price: Low to High'),
  priceHighLow('Price: High to Low'),
  topRated('Top Rated');

  const SortOption(this.label);

  final String label;
}

/// A grid of products with search, category filter and price sorting.
class ProductsScreen extends StatefulWidget {
  const ProductsScreen({
    super.key,
    this.title = 'All Products',
    this.initialCategory,
    this.initialQuery = '',
    this.source,
  });

  final String title;
  final ProductCategory? initialCategory;
  final String initialQuery;

  /// A custom list to show (for example only the featured products).
  /// When null, all products are used.
  final List<Product>? source;

  @override
  State<ProductsScreen> createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  late final TextEditingController _searchController;
  late String _query;
  ProductCategory? _category;
  SortOption _sort = SortOption.recommended;

  @override
  void initState() {
    super.initState();
    _query = widget.initialQuery;
    _category = widget.initialCategory;
    _searchController = TextEditingController(text: widget.initialQuery);
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  /// Applies the search text, the category filter and the sort order.
  List<Product> get _results {
    final List<Product> base = widget.source ?? sampleProducts;
    final String query = _query.trim().toLowerCase();

    final List<Product> list = base.where((product) {
      final bool matchesCategory =
          _category == null || product.category == _category;
      final bool matchesQuery = query.isEmpty ||
          product.name.toLowerCase().contains(query) ||
          product.brand.toLowerCase().contains(query) ||
          product.category.label.toLowerCase().contains(query);
      return matchesCategory && matchesQuery;
    }).toList();

    switch (_sort) {
      case SortOption.priceLowHigh:
        list.sort((a, b) => a.price.compareTo(b.price));
      case SortOption.priceHighLow:
        list.sort((a, b) => b.price.compareTo(a.price));
      case SortOption.topRated:
        list.sort((a, b) => b.rating.compareTo(a.rating));
      case SortOption.recommended:
        break;
    }
    return list;
  }

  void _clearFilters() {
    setState(() {
      _query = '';
      _searchController.clear();
      _category = null;
    });
  }

  Widget _buildChip(String label, ProductCategory? category) {
    final bool selected = _category == category;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label),
        selected: selected,
        showCheckmark: false,
        onSelected: (_) => setState(() => _category = category),
        backgroundColor: Colors.white,
        selectedColor: AppColors.navy,
        side: BorderSide(
          color: selected ? AppColors.navy : AppColors.border,
        ),
        shape: const StadiumBorder(),
        labelStyle: TextStyle(
          fontWeight: FontWeight.w700,
          color: selected ? Colors.white : AppColors.navy,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final List<Product> results = _results;

    return Scaffold(
      appBar: AppBar(
        title: Text(widget.title),
        actions: [
          PopupMenuButton<SortOption>(
            tooltip: 'Sort',
            icon: const Icon(Icons.sort_rounded),
            initialValue: _sort,
            onSelected: (option) => setState(() => _sort = option),
            itemBuilder: (context) => [
              for (final option in SortOption.values)
                CheckedPopupMenuItem<SortOption>(
                  value: option,
                  checked: option == _sort,
                  child: Text(option.label),
                ),
            ],
          ),
          const CartIconButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: Column(
        children: [
          // ---- Search box ----
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 4, 20, 0),
            child: TextField(
              controller: _searchController,
              onChanged: (value) => setState(() => _query = value),
              decoration: appInputDecoration(
                hint: 'Search products...',
                icon: Icons.search_rounded,
                suffix: _query.isEmpty
                    ? null
                    : IconButton(
                        tooltip: 'Clear',
                        icon: const Icon(Icons.close_rounded),
                        onPressed: () {
                          _searchController.clear();
                          setState(() => _query = '');
                        },
                      ),
              ),
            ),
          ),

          // ---- Category chips ----
          SizedBox(
            height: 56,
            child: ListView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
              children: [
                _buildChip('All', null),
                for (final category in ProductCategory.values)
                  _buildChip(category.label, category),
              ],
            ),
          ),

          // ---- Result count and current sort ----
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${results.length} ${results.length == 1 ? 'product' : 'products'}',
                  style: const TextStyle(
                    fontWeight: FontWeight.w700,
                    color: AppColors.navy,
                  ),
                ),
                Text(
                  _sort.label,
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
              ],
            ),
          ),

          // ---- Product grid ----
          Expanded(
            child: results.isEmpty
                ? EmptyState(
                    icon: Icons.search_off_rounded,
                    title: 'No products found',
                    message: 'Try another search word or choose a different '
                        'category.',
                    actionLabel: 'Clear filters',
                    onAction: _clearFilters,
                  )
                : GridView.builder(
                    padding: const EdgeInsets.fromLTRB(20, 4, 20, 24),
                    itemCount: results.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                      crossAxisCount: 2,
                      crossAxisSpacing: 14,
                      mainAxisSpacing: 14,
                      childAspectRatio: 0.62,
                    ),
                    itemBuilder: (context, index) => ProductCard(
                      product: results[index],
                      heroPrefix: 'products',
                    ),
                  ),
          ),
        ],
      ),
    );
  }
}

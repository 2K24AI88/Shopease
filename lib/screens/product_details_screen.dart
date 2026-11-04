import 'package:flutter/material.dart';

import '../data/sample_products.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/wishlist_service.dart';
import '../utils/app_feedback.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/cart_icon_button.dart';
import '../widgets/custom_button.dart';
import '../widgets/product_card.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import '../widgets/rating_row.dart';
import '../widgets/section_header.dart';
import 'checkout_screen.dart';

/// Shows everything about one product and lets the user buy it.
class ProductDetailsScreen extends StatefulWidget {
  const ProductDetailsScreen({
    super.key,
    required this.product,
    required this.heroTag,
  });

  final Product product;

  /// Same tag as the picture on the product card, so the picture "flies" from
  /// the card to this screen.
  final String heroTag;

  @override
  State<ProductDetailsScreen> createState() => _ProductDetailsScreenState();
}

class _ProductDetailsScreenState extends State<ProductDetailsScreen> {
  int _quantity = 1;
  int _imageIndex = 0;

  Product get _product => widget.product;

  void _increase() {
    if (_quantity < _product.stock) {
      setState(() => _quantity++);
    } else {
      showAppSnack(context, 'Only ${_product.stock} available in stock');
    }
  }

  void _decrease() {
    if (_quantity > 1) {
      setState(() => _quantity--);
    }
  }

  void _toggleWishlist() {
    final bool added = WishlistService.instance.toggle(_product);
    showAppSnack(
      context,
      added ? 'Added to your wishlist' : 'Removed from your wishlist',
    );
  }

  void _buyNow() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => CheckoutScreen(
          items: [CartItem(product: _product, quantity: _quantity)],
          fromCart: false,
        ),
      ),
    );
  }

  Widget _stockInfo() {
    final Product product = _product;
    final Color color;
    final String text;
    if (product.stock <= 0) {
      color = AppColors.danger;
      text = 'Out of stock';
    } else if (product.isLowStock) {
      color = AppColors.orange;
      text = 'Only ${product.stock} left in stock';
    } else {
      color = AppColors.success;
      text = 'In stock  ·  ${product.stock} available';
    }
    return Row(
      children: [
        Icon(Icons.inventory_2_outlined, size: 18, color: color),
        const SizedBox(width: 6),
        Text(
          text,
          style: TextStyle(
            color: color,
            fontWeight: FontWeight.w700,
            fontSize: 14,
          ),
        ),
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final Product product = _product;
    final List<String> images = product.images;
    final List<Product> related = productsInCategory(product.category)
        .where((item) => item.id != product.id)
        .toList();

    return Scaffold(
      appBar: AppBar(
        actions: [
          ListenableBuilder(
            listenable: WishlistService.instance,
            builder: (context, _) {
              final bool isFavourite =
                  WishlistService.instance.contains(product);
              return IconButton(
                tooltip: isFavourite
                    ? 'Remove from wishlist'
                    : 'Add to wishlist',
                onPressed: _toggleWishlist,
                icon: Icon(
                  isFavourite
                      ? Icons.favorite_rounded
                      : Icons.favorite_border_rounded,
                  color: isFavourite ? AppColors.danger : AppColors.navy,
                ),
              );
            },
          ),
          const CartIconButton(),
          const SizedBox(width: 4),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          // ---- Big picture (swipe for more pictures) ----
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20),
            child: SizedBox(
              height: 320,
              child: Stack(
                children: [
                  Positioned.fill(
                    child: Hero(
                      tag: widget.heroTag,
                      child: ClipRRect(
                        borderRadius: BorderRadius.circular(24),
                        child: PageView.builder(
                          itemCount: images.length,
                          onPageChanged: (index) =>
                              setState(() => _imageIndex = index),
                          itemBuilder: (context, index) => ProductImage(
                            url: images[index],
                            category: product.category,
                            padding: const EdgeInsets.all(16),
                          ),
                        ),
                      ),
                    ),
                  ),
                  if (product.hasDiscount)
                    Positioned(
                      top: 14,
                      left: 14,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 5,
                        ),
                        decoration: BoxDecoration(
                          color: AppColors.orange,
                          borderRadius: BorderRadius.circular(10),
                        ),
                        child: Text(
                          '-${product.discountPercent}% OFF',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 12,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                  if (images.length > 1)
                    Positioned(
                      bottom: 12,
                      left: 0,
                      right: 0,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          for (int i = 0; i < images.length; i++)
                            AnimatedContainer(
                              duration: const Duration(milliseconds: 250),
                              margin: const EdgeInsets.symmetric(horizontal: 3),
                              width: i == _imageIndex ? 20 : 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: i == _imageIndex
                                    ? AppColors.orange
                                    : AppColors.navy.withValues(alpha: 0.2),
                                borderRadius: BorderRadius.circular(4),
                              ),
                            ),
                        ],
                      ),
                    ),
                ],
              ),
            ),
          ),

          // ---- Name, rating, price, stock ----
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 0),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: product.category.color.withValues(alpha: 0.12),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        product.category.label,
                        style: TextStyle(
                          color: product.category.color,
                          fontSize: 12,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Flexible(
                      child: Text(
                        'by ${product.brand}',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: AppColors.textMuted,
                          fontSize: 13,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  product.name,
                  style: const TextStyle(
                    fontSize: 26,
                    height: 1.15,
                    fontWeight: FontWeight.w900,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 8),
                RatingRow(
                  rating: product.rating,
                  reviewCount: product.reviewCount,
                  size: 18,
                ),
                const SizedBox(height: 14),
                Wrap(
                  crossAxisAlignment: WrapCrossAlignment.center,
                  spacing: 10,
                  children: [
                    Text(
                      formatPrice(product.price),
                      style: const TextStyle(
                        fontSize: 30,
                        fontWeight: FontWeight.w900,
                        color: AppColors.navy,
                      ),
                    ),
                    if (product.hasDiscount)
                      Text(
                        formatPrice(product.oldPrice!),
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.textMuted,
                          decoration: TextDecoration.lineThrough,
                        ),
                      ),
                  ],
                ),
                const SizedBox(height: 10),
                _stockInfo(),
                const SizedBox(height: 20),
                const Divider(),
                const SizedBox(height: 20),
                const Text(
                  'Description',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.w800,
                    color: AppColors.navy,
                  ),
                ),
                const SizedBox(height: 8),
                Text(
                  product.description,
                  style: const TextStyle(
                    fontSize: 15,
                    height: 1.55,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 20),
                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    children: [
                      _InfoRow(
                        icon: Icons.local_shipping_outlined,
                        text: product.shipping,
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.verified_user_outlined,
                        text: product.warranty,
                      ),
                      const SizedBox(height: 12),
                      _InfoRow(
                        icon: Icons.assignment_return_outlined,
                        text: product.returnPolicy,
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),

                // ---- Quantity ----
                Row(
                  children: [
                    const Text(
                      'Quantity',
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                        color: AppColors.navy,
                      ),
                    ),
                    const Spacer(),
                    QuantityStepper(
                      quantity: _quantity,
                      canDecrease: _quantity > 1,
                      onDecrease: _decrease,
                      onIncrease: _increase,
                    ),
                  ],
                ),
                const SizedBox(height: 6),
                Align(
                  alignment: Alignment.centerRight,
                  child: Text(
                    'Total: ${formatPrice(product.price * _quantity)}',
                    style: const TextStyle(
                      fontSize: 14,
                      color: AppColors.textMuted,
                    ),
                  ),
                ),
                const SizedBox(height: 16),

                // ---- Wishlist button ----
                ListenableBuilder(
                  listenable: WishlistService.instance,
                  builder: (context, _) {
                    final bool isFavourite =
                        WishlistService.instance.contains(product);
                    return CustomButton(
                      label: isFavourite
                          ? 'Remove from Wishlist'
                          : 'Add to Wishlist',
                      icon: isFavourite
                          ? Icons.favorite_rounded
                          : Icons.favorite_border_rounded,
                      outlined: true,
                      expanded: true,
                      onPressed: _toggleWishlist,
                    );
                  },
                ),
              ],
            ),
          ),

          // ---- Related products ----
          if (related.isNotEmpty) ...[
            const SectionHeader(title: 'You may also like'),
            SizedBox(
              height: 268,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: const EdgeInsets.symmetric(horizontal: 20),
                itemCount: related.length,
                separatorBuilder: (context, index) => const SizedBox(width: 14),
                itemBuilder: (context, index) => SizedBox(
                  width: 170,
                  child: ProductCard(
                    product: related[index],
                    heroPrefix: 'related',
                  ),
                ),
              ),
            ),
          ],
        ],
      ),

      // ---- Add to Cart / Buy Now bar ----
      bottomNavigationBar: Container(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
        decoration: BoxDecoration(
          color: Colors.white,
          boxShadow: [
            BoxShadow(
              color: AppColors.navy.withValues(alpha: 0.08),
              blurRadius: 16,
              offset: const Offset(0, -4),
            ),
          ],
        ),
        child: SafeArea(
          top: false,
          child: Row(
            children: [
              Expanded(
                child: CustomButton(
                  label: 'Add to Cart',
                  icon: Icons.add_shopping_cart_rounded,
                  outlined: true,
                  expanded: true,
                  onPressed: product.stock > 0
                      ? () => addToCartWithFeedback(
                            context,
                            product,
                            quantity: _quantity,
                          )
                      : null,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: CustomButton(
                  label: 'Buy Now',
                  icon: Icons.bolt_rounded,
                  expanded: true,
                  onPressed: product.stock > 0 ? _buyNow : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _InfoRow extends StatelessWidget {
  const _InfoRow({required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon, size: 22, color: AppColors.orange),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.w600,
              color: AppColors.navy,
            ),
          ),
        ),
      ],
    );
  }
}

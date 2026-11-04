import 'package:flutter/material.dart';

import '../models/cart_item.dart';
import '../models/product.dart';
import '../services/cart_service.dart';
import '../utils/app_feedback.dart';
import '../utils/app_navigation.dart';
import '../utils/app_theme.dart';
import '../utils/formatters.dart';
import '../widgets/custom_button.dart';
import '../widgets/empty_state.dart';
import '../widgets/price_row.dart';
import '../widgets/product_image.dart';
import '../widgets/quantity_stepper.dart';
import 'checkout_screen.dart';
import 'product_details_screen.dart';

/// The cart tab: items, quantities, totals and the checkout button.
class CartScreen extends StatelessWidget {
  const CartScreen({super.key});

  Future<void> _confirmClear(BuildContext context) async {
    final bool? confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Clear cart?'),
        content: const Text('All items will be removed from your cart.'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Clear'),
          ),
        ],
      ),
    );
    if (confirmed == true) {
      CartService.instance.clear();
    }
  }

  @override
  Widget build(BuildContext context) {
    // Rebuilds automatically whenever the cart changes.
    return ListenableBuilder(
      listenable: CartService.instance,
      builder: (context, _) {
        final CartService cart = CartService.instance;
        final List<CartItem> items = cart.items;

        return Scaffold(
          appBar: AppBar(
            title: const Text('My Cart'),
            actions: [
              if (items.isNotEmpty)
                IconButton(
                  tooltip: 'Clear cart',
                  icon: const Icon(Icons.delete_sweep_outlined),
                  onPressed: () => _confirmClear(context),
                ),
              const SizedBox(width: 4),
            ],
          ),
          body: items.isEmpty
              ? EmptyState(
                  icon: Icons.shopping_cart_outlined,
                  title: 'Your cart is empty',
                  message: "Looks like you haven't added anything yet. "
                      'Browse our products and find something you love.',
                  actionLabel: 'Start Shopping',
                  onAction: () => currentTab.value = AppTab.home,
                )
              : Column(
                  children: [
                    Expanded(
                      child: ListView.separated(
                        padding: const EdgeInsets.fromLTRB(20, 8, 20, 16),
                        itemCount: items.length,
                        separatorBuilder: (context, index) =>
                            const SizedBox(height: 12),
                        itemBuilder: (context, index) =>
                            _CartTile(item: items[index]),
                      ),
                    ),
                    _SummaryPanel(cart: cart),
                  ],
                ),
        );
      },
    );
  }
}

/// One product line of the cart.
class _CartTile extends StatelessWidget {
  const _CartTile({required this.item});

  final CartItem item;

  void _openDetails(BuildContext context) {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => ProductDetailsScreen(
          product: item.product,
          heroTag: 'cart-${item.product.id}',
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final Product product = item.product;

    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(20),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.05),
            blurRadius: 14,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _openDetails(context),
            child: ClipRRect(
              borderRadius: BorderRadius.circular(14),
              child: SizedBox(
                width: 92,
                height: 92,
                child: ProductImage(
                  url: product.imageUrl,
                  category: product.category,
                  padding: const EdgeInsets.all(6),
                ),
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Expanded(
                      child: GestureDetector(
                        onTap: () => _openDetails(context),
                        child: Text(
                          product.name,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontSize: 15,
                            height: 1.2,
                            fontWeight: FontWeight.w700,
                            color: AppColors.navy,
                          ),
                        ),
                      ),
                    ),
                    InkWell(
                      borderRadius: BorderRadius.circular(20),
                      onTap: () {
                        CartService.instance.remove(product);
                        showAppSnack(context, '${product.name} removed');
                      },
                      child: const Padding(
                        padding: EdgeInsets.all(4),
                        child: Icon(
                          Icons.delete_outline_rounded,
                          size: 22,
                          color: AppColors.danger,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 2),
                Text(
                  '${formatPrice(product.price)} each',
                  style: const TextStyle(
                    fontSize: 13,
                    color: AppColors.textMuted,
                  ),
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    QuantityStepper(
                      quantity: item.quantity,
                      canDecrease: item.quantity > 1,
                      onDecrease: () => CartService.instance.decrease(item),
                      onIncrease: () {
                        final bool ok = CartService.instance.increase(item);
                        if (!ok) {
                          showAppSnack(
                            context,
                            'Only ${product.stock} available in stock',
                          );
                        }
                      },
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Align(
                        alignment: Alignment.centerRight,
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            formatPrice(item.total),
                            style: const TextStyle(
                              fontSize: 17,
                              fontWeight: FontWeight.w900,
                              color: AppColors.navy,
                            ),
                          ),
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

/// Subtotal, delivery fee, total and the checkout button.
class _SummaryPanel extends StatelessWidget {
  const _SummaryPanel({required this.cart});

  final CartService cart;

  @override
  Widget build(BuildContext context) {
    final double subtotal = cart.subtotal;
    final double remaining = CartService.freeDeliveryThreshold - subtotal;
    final bool freeDelivery = remaining <= 0;

    return Container(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(26)),
        boxShadow: [
          BoxShadow(
            color: AppColors.navy.withValues(alpha: 0.08),
            blurRadius: 18,
            offset: const Offset(0, -4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Free delivery progress
          if (freeDelivery)
            const Row(
              children: [
                Icon(
                  Icons.check_circle_rounded,
                  size: 18,
                  color: AppColors.success,
                ),
                SizedBox(width: 6),
                Text(
                  "You've unlocked FREE delivery!",
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w700,
                    color: AppColors.success,
                  ),
                ),
              ],
            )
          else ...[
            Align(
              alignment: Alignment.centerLeft,
              child: Text(
                'Add ${formatPrice(remaining)} more for FREE delivery',
                style: const TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                  color: AppColors.textMuted,
                ),
              ),
            ),
            const SizedBox(height: 8),
            LinearProgressIndicator(
              value: (subtotal / CartService.freeDeliveryThreshold)
                  .clamp(0.0, 1.0)
                  .toDouble(),
              minHeight: 6,
              borderRadius: BorderRadius.circular(4),
              backgroundColor: AppColors.orangeSoft,
            ),
          ],
          const SizedBox(height: 12),
          PriceRow(label: 'Subtotal', value: formatPrice(subtotal)),
          PriceRow(
            label: 'Delivery fee',
            value: cart.deliveryFee == 0 ? 'FREE' : formatPrice(cart.deliveryFee),
            valueColor: cart.deliveryFee == 0 ? AppColors.success : null,
          ),
          const Padding(
            padding: EdgeInsets.symmetric(vertical: 6),
            child: Divider(),
          ),
          PriceRow(label: 'Total', value: formatPrice(cart.total), bold: true),
          const SizedBox(height: 12),
          CustomButton(
            label: 'Proceed to Checkout',
            icon: Icons.lock_outline_rounded,
            expanded: true,
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute(
                builder: (_) => CheckoutScreen(
                  items: cart.items,
                  fromCart: true,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

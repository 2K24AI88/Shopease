import 'package:flutter/material.dart';

import '../services/cart_service.dart';
import '../utils/app_navigation.dart';
import '../utils/app_theme.dart';

/// A shopping bag icon with a badge showing how many items are in the cart.
/// Tapping it opens the cart tab.
class CartIconButton extends StatelessWidget {
  const CartIconButton({super.key});

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: CartService.instance,
      builder: (context, _) {
        final int count = CartService.instance.totalQuantity;
        return IconButton(
          tooltip: 'Cart',
          onPressed: () => goToTab(context, AppTab.cart),
          icon: Badge(
            isLabelVisible: count > 0,
            label: Text('$count'),
            backgroundColor: AppColors.orange,
            textColor: Colors.white,
            child: const Icon(Icons.shopping_bag_outlined),
          ),
        );
      },
    );
  }
}

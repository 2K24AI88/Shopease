import 'package:flutter/material.dart';

import '../models/product.dart';
import '../services/cart_service.dart';
import 'app_navigation.dart';
import 'app_theme.dart';

/// Shows a short message at the bottom of the screen.
void showAppSnack(BuildContext context, String message) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  messenger.hideCurrentSnackBar();
  messenger.showSnackBar(
    SnackBar(
      content: Text(message),
      duration: const Duration(milliseconds: 1800),
    ),
  );
}

/// Adds a product to the cart and tells the user what happened.
void addToCartWithFeedback(
  BuildContext context,
  Product product, {
  int quantity = 1,
}) {
  final ScaffoldMessengerState messenger = ScaffoldMessenger.of(context);
  final NavigatorState navigator = Navigator.of(context);

  final bool added = CartService.instance.add(product, quantity: quantity);
  messenger.hideCurrentSnackBar();

  if (!added) {
    messenger.showSnackBar(
      SnackBar(
        content: Text('Sorry, only ${product.stock} available in stock'),
        duration: const Duration(seconds: 2),
      ),
    );
    return;
  }

  messenger.showSnackBar(
    SnackBar(
      content: Text('${product.name} added to cart'),
      duration: const Duration(seconds: 2),
      action: SnackBarAction(
        label: 'VIEW CART',
        textColor: AppColors.orange,
        onPressed: () {
          currentTab.value = AppTab.cart;
          navigator.popUntil((route) => route.isFirst);
        },
      ),
    ),
  );
}

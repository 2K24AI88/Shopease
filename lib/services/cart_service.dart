import 'package:flutter/foundation.dart';

import '../data/sample_products.dart';
import '../models/cart_item.dart';
import '../models/product.dart';
import 'storage_service.dart';

/// Holds the shopping cart. It is a ChangeNotifier: whenever the cart
/// changes it calls notifyListeners(), and every screen that listens
/// (cart badge, cart screen...) rebuilds by itself.
class CartService extends ChangeNotifier {
  CartService._();

  static final CartService instance = CartService._();

  /// Orders of this amount or more get free delivery.
  static const double freeDeliveryThreshold = 100;
  static const double flatDeliveryFee = 4.99;

  final List<CartItem> _items = [];

  List<CartItem> get items => List.unmodifiable(_items);

  bool get isEmpty => _items.isEmpty;

  /// Total number of pieces (used for the badge on the cart icon).
  int get totalQuantity => _items.fold(0, (sum, item) => sum + item.quantity);

  double get subtotal => _items.fold(0.0, (sum, item) => sum + item.total);

  double get deliveryFee => deliveryFeeFor(subtotal);

  double get total => subtotal + deliveryFee;

  /// Delivery fee rule: free above the threshold, flat fee below it,
  /// nothing at all for an empty basket.
  static double deliveryFeeFor(double subtotal) {
    if (subtotal <= 0) return 0;
    if (subtotal >= freeDeliveryThreshold) return 0;
    return flatDeliveryFee;
  }

  /// Restores the cart that was saved before the app was closed.
  void load() {
    _items.clear();
    final Map<int, int> saved = StorageService.instance.loadCart();
    saved.forEach((id, quantity) {
      final Product? product = findProductById(id);
      if (product != null && product.stock > 0) {
        _items.add(
          CartItem(
            product: product,
            quantity: quantity.clamp(1, product.stock).toInt(),
          ),
        );
      }
    });
    notifyListeners();
  }

  int quantityOf(Product product) {
    for (final item in _items) {
      if (item.product.id == product.id) return item.quantity;
    }
    return 0;
  }

  /// Adds [quantity] pieces. Returns false when there is not enough stock.
  bool add(Product product, {int quantity = 1}) {
    final int index = _items.indexWhere((item) => item.product.id == product.id);

    if (index == -1) {
      if (quantity > product.stock) return false;
      _items.add(CartItem(product: product, quantity: quantity));
    } else {
      final CartItem item = _items[index];
      if (item.quantity + quantity > product.stock) return false;
      item.quantity += quantity;
    }

    _commit();
    return true;
  }

  /// Adds one more piece. Returns false when the stock limit is reached.
  bool increase(CartItem item) {
    if (item.quantity >= item.product.stock) return false;
    item.quantity++;
    _commit();
    return true;
  }

  /// Removes one piece (never goes below 1, use [remove] to delete).
  void decrease(CartItem item) {
    if (item.quantity <= 1) return;
    item.quantity--;
    _commit();
  }

  void remove(Product product) {
    _items.removeWhere((item) => item.product.id == product.id);
    _commit();
  }

  void clear() {
    if (_items.isEmpty) return;
    _items.clear();
    _commit();
  }

  void _commit() {
    StorageService.instance.saveCart({
      for (final item in _items) item.product.id: item.quantity,
    });
    notifyListeners();
  }
}

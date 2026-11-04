import 'package:flutter/foundation.dart';

import '../data/sample_products.dart';
import '../models/product.dart';
import 'storage_service.dart';

/// Holds the favourite products (only their ids are saved).
class WishlistService extends ChangeNotifier {
  WishlistService._();

  static final WishlistService instance = WishlistService._();

  final List<int> _ids = [];

  int get count => _ids.length;

  bool get isEmpty => _ids.isEmpty;

  /// The favourite products, newest first.
  List<Product> get products {
    final List<Product> result = [];
    for (final id in _ids) {
      final Product? product = findProductById(id);
      if (product != null) result.add(product);
    }
    return result;
  }

  void load() {
    _ids
      ..clear()
      ..addAll(StorageService.instance.loadWishlist());
    notifyListeners();
  }

  bool contains(Product product) => _ids.contains(product.id);

  /// Adds the product if it is not a favourite yet, otherwise removes it.
  /// Returns true when the product is now a favourite.
  bool toggle(Product product) {
    final bool added = !_ids.contains(product.id);
    if (added) {
      _ids.insert(0, product.id);
    } else {
      _ids.remove(product.id);
    }
    _commit();
    return added;
  }

  void remove(Product product) {
    _ids.remove(product.id);
    _commit();
  }

  void clear() {
    if (_ids.isEmpty) return;
    _ids.clear();
    _commit();
  }

  void _commit() {
    StorageService.instance.saveWishlist(List<int>.from(_ids));
    notifyListeners();
  }
}

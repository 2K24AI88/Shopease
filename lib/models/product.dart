import 'package:flutter/material.dart';

/// The six shop categories. An enum keeps the name, icon and colour of each
/// category in one place.
enum ProductCategory {
  electronics('Electronics', Icons.devices_other_rounded, Color(0xFF3B6EF5)),
  fashion('Fashion', Icons.checkroom_rounded, Color(0xFFE6498A)),
  beauty('Beauty', Icons.spa_rounded, Color(0xFF9B5DE5)),
  home('Home & Living', Icons.chair_rounded, Color(0xFF1E9E5A)),
  accessories('Accessories', Icons.watch_rounded, Color(0xFFFF7A1A)),
  sports('Sports', Icons.sports_basketball_rounded, Color(0xFFE5484D));

  const ProductCategory(this.label, this.icon, this.color);

  final String label;
  final IconData icon;
  final Color color;
}

/// One product of the shop.
class Product {
  const Product({
    required this.id,
    required this.name,
    required this.description,
    required this.brand,
    required this.price,
    this.oldPrice,
    required this.rating,
    required this.reviewCount,
    required this.stock,
    required this.category,
    required this.imageUrl,
    required this.gallery,
    required this.shipping,
    required this.warranty,
    required this.returnPolicy,
    this.isFeatured = false,
    this.isPopular = false,
  });

  final int id;
  final String name;
  final String description;
  final String brand;
  final double price;
  final double? oldPrice;
  final double rating;
  final int reviewCount;

  /// How many items are available.
  final int stock;
  final ProductCategory category;

  /// Small picture used in lists and cards.
  final String imageUrl;

  /// Larger pictures shown on the details screen.
  final List<String> gallery;
  final String shipping;
  final String warranty;
  final String returnPolicy;
  final bool isFeatured;
  final bool isPopular;

  bool get hasDiscount => oldPrice != null && oldPrice! > price;

  int get discountPercent {
    if (!hasDiscount) return 0;
    return (((oldPrice! - price) / oldPrice!) * 100).round();
  }

  bool get isLowStock => stock <= 10;

  /// Pictures for the details screen (falls back to the small picture).
  List<String> get images => gallery.isEmpty ? [imageUrl] : gallery;
}

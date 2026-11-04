import 'package:flutter/material.dart';

import '../models/product.dart';

/// Loads a product picture from the internet.
/// While it loads a small spinner is shown, and if the picture cannot be
/// loaded (no internet, bad link) a coloured fallback with the category icon
/// is shown instead, so the screen never looks broken.
///
/// It fills the space it is given, so always put it inside a SizedBox,
/// Expanded, AspectRatio or similar.
class ProductImage extends StatelessWidget {
  const ProductImage({
    super.key,
    required this.url,
    required this.category,
    this.fit = BoxFit.contain,
    this.padding = EdgeInsets.zero,
  });

  final String url;
  final ProductCategory category;
  final BoxFit fit;
  final EdgeInsetsGeometry padding;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: double.infinity,
      height: double.infinity,
      color: category.color.withValues(alpha: 0.08),
      padding: padding,
      child: Image.network(
        url,
        fit: fit,
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;
          final int? expected = progress.expectedTotalBytes;
          return Center(
            child: SizedBox(
              width: 24,
              height: 24,
              child: CircularProgressIndicator(
                strokeWidth: 2.4,
                color: category.color,
                value: expected == null
                    ? null
                    : progress.cumulativeBytesLoaded / expected,
              ),
            ),
          );
        },
        errorBuilder: (context, error, stackTrace) =>
            _FallbackArt(category: category),
      ),
    );
  }
}

class _FallbackArt extends StatelessWidget {
  const _FallbackArt({required this.category});

  final ProductCategory category;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [
            category.color.withValues(alpha: 0.22),
            category.color.withValues(alpha: 0.06),
          ],
        ),
      ),
      child: Center(
        child: Icon(
          category.icon,
          size: 40,
          color: category.color.withValues(alpha: 0.7),
        ),
      ),
    );
  }
}

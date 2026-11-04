import 'package:flutter/material.dart';

import '../utils/app_theme.dart';

/// A star followed by the rating, and optionally the number of reviews.
class RatingRow extends StatelessWidget {
  const RatingRow({
    super.key,
    required this.rating,
    this.reviewCount,
    this.size = 16,
  });

  final double rating;
  final int? reviewCount;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 2, color: AppColors.star),
        const SizedBox(width: 3),
        Text(
          rating.toStringAsFixed(1),
          style: TextStyle(
            fontSize: size - 3,
            fontWeight: FontWeight.w700,
            color: AppColors.navy,
          ),
        ),
        if (reviewCount != null) ...[
          const SizedBox(width: 4),
          Text(
            '($reviewCount reviews)',
            style: TextStyle(
              fontSize: size - 3,
              color: AppColors.textMuted,
            ),
          ),
        ],
      ],
    );
  }
}

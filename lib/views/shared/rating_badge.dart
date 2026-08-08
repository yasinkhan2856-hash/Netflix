import 'package:flutter/material.dart';
import '../../app/theme/app_colors.dart';
import '../../app/theme/app_typography.dart';

class RatingBadge extends StatelessWidget {
  final double rating;
  final double iconSize;
  final TextStyle? style;

  const RatingBadge({
    super.key,
    required this.rating,
    this.iconSize = 14,
    this.style,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
      decoration: BoxDecoration(
        color: Colors.black.withOpacity(0.7),
        borderRadius: BorderRadius.circular(6),
        border: Border.all(color: AppColors.imdbGold.withOpacity(0.5), width: 0.8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            color: AppColors.imdbGold,
            size: iconSize,
          ),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: style ??
                AppTypography.labelSmall.copyWith(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
          ),
        ],
      ),
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class RatingBadge extends StatelessWidget {
  const RatingBadge({super.key, required this.rating, this.compact = false});

  final double rating;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: compact ? 6 : 8,
        vertical: compact ? 2 : 4,
      ),
      decoration: BoxDecoration(
        color: AppTheme.imageSurface,
        borderRadius: BorderRadius.circular(8),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            Icons.star_rounded,
            size: compact ? 14 : 16,
            color: AppTheme.inkPrimary,
          ),
          const SizedBox(width: 3),
          Text(
            rating.toStringAsFixed(1),
            style: (compact ? textTheme.labelSmall : textTheme.labelMedium)
                ?.copyWith(
                  fontWeight: FontWeight.w700,
                  color: AppTheme.inkPrimary,
                ),
          ),
        ],
      ),
    );
  }
}

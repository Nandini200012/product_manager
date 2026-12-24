import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class GalleryThumbnailStrip extends StatelessWidget {
  const GalleryThumbnailStrip({
    super.key,
    required this.images,
    required this.currentIndex,
    required this.onTap,
    this.height = 68,
    this.itemWidth = 52,
    this.itemBackground = AppTheme.imageSurface,
  });

  final List<String> images;
  final int currentIndex;
  final ValueChanged<int> onTap;
  final double height;
  final double itemWidth;
  final Color itemBackground;

  @override
  Widget build(BuildContext context) {
    final primaryColor = Theme.of(context).colorScheme.primary;
    return SizedBox(
      height: height,
      child: ListView.separated(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
        scrollDirection: Axis.horizontal,
        itemCount: images.length,
        separatorBuilder: (_, _) => const SizedBox(width: 8),
        itemBuilder: (context, index) {
          final isSelected = index == currentIndex;
          return GestureDetector(
            onTap: () => onTap(index),
            child: Container(
              width: itemWidth,
              decoration: BoxDecoration(
                color: itemBackground,
                borderRadius: BorderRadius.circular(10),
                border: Border.all(
                  color: isSelected ? primaryColor : AppTheme.cardBorder,
                  width: isSelected ? 2 : 1,
                ),
              ),
              clipBehavior: Clip.antiAlias,
              child: Image.network(
                images[index],
                fit: BoxFit.cover,
                errorBuilder: (context, error, stackTrace) => const Icon(
                  Icons.broken_image_outlined,
                  size: 18,
                  color: Color(0xFF94A3B8),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

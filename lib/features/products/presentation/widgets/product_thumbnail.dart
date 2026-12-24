import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({
    super.key,
    required this.productId,
    required this.imageUrl,
    required this.discountPercentage,
    this.width,
    this.height,
    this.borderRadius = 14,
  });

  final int productId;
  final String imageUrl;
  final double discountPercentage;
  final double? width;
  final double? height;
  final double borderRadius;

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        Hero(
          tag: 'product-image-$productId',
          child: Container(
            width: width,
            height: height,
            decoration: BoxDecoration(
              color: AppTheme.imageSurface,
              borderRadius: BorderRadius.circular(borderRadius),
            ),
            clipBehavior: Clip.antiAlias,
            child: imageUrl.isEmpty
                ? const Center(
                    child: Icon(Icons.image_not_supported_outlined, size: 32),
                  )
                : Image.network(
                    imageUrl,
                    fit: BoxFit.cover,
                    loadingBuilder: (context, child, loadingProgress) {
                      if (loadingProgress == null) return child;
                      return const Center(
                        child: SizedBox(
                          width: 20,
                          height: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      );
                    },
                    errorBuilder: (context, error, stackTrace) => const Center(
                      child: Icon(
                        Icons.broken_image_outlined,
                        color: Color(0xFF94A3B8),
                        size: 28,
                      ),
                    ),
                  ),
          ),
        ),
        if (discountPercentage > 0)
          Positioned(
            top: 8,
            left: 8,
            child: Container(
              padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 3),
              decoration: BoxDecoration(
                color: AppTheme.discountBadge,
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                '-${discountPercentage.round()}%',
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 10,
                  fontWeight: FontWeight.w800,
                ),
              ),
            ),
          ),
      ],
    );
  }
}

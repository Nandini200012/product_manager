import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';

class ProductThumbnail extends StatelessWidget {
  const ProductThumbnail({
    super.key,
    required this.productId,
    required this.imageUrl,
    this.width,
    this.height,
    this.borderRadius = 14,
    this.padding = 8,
  });

  final int productId;
  final String imageUrl;
  final double? width;
  final double? height;
  final double borderRadius;
  final double padding;

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: 'product-image-$productId',
      child: Container(
        width: width,
        height: height,
        padding: EdgeInsets.all(padding),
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
                fit: BoxFit.contain,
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
    );
  }
}

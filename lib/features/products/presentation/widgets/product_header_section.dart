import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/product.dart';
import 'product_price_card.dart';

class ProductHeaderSection extends StatelessWidget {
  const ProductHeaderSection({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          product.title,
          style: theme.textTheme.headlineSmall?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppTheme.inkPrimary,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 16),
        ProductPriceCard(product: product),
        const SizedBox(height: 20),
        Text(
          'Description',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppTheme.inkPrimary,
          ),
        ),
        const SizedBox(height: 8),
        Text(
          product.description,
          style: theme.textTheme.bodyMedium?.copyWith(
            height: 1.6,
            color: AppTheme.inkSecondary,
          ),
        ),
      ],
    );
  }
}

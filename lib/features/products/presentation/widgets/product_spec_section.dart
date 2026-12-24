import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/product.dart';
import 'info_row.dart';
import 'rating_badge.dart';
import 'review_card.dart';

class ProductSpecSection extends StatelessWidget {
  const ProductSpecSection({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          'Specifications & Policies',
          style: theme.textTheme.titleMedium?.copyWith(
            fontWeight: FontWeight.w800,
            color: AppTheme.inkPrimary,
          ),
        ),
        const SizedBox(height: 10),
        Card(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Column(children: _buildSpecRows()),
          ),
        ),
        if (product.reviews.isNotEmpty) ...[
          const SizedBox(height: 24),
          Row(
            children: [
              Expanded(
                child: Text(
                  'Customer Reviews (${product.reviews.length})',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                    color: AppTheme.inkPrimary,
                  ),
                ),
              ),
              const SizedBox(width: 8),
              RatingBadge(rating: product.rating, compact: true),
            ],
          ),
          const SizedBox(height: 10),
          ...product.reviews.map(
            (review) => Padding(
              padding: const EdgeInsets.only(bottom: 10),
              child: ReviewCard(review: review),
            ),
          ),
        ],
      ],
    );
  }

  List<Widget> _buildSpecRows() {
    final rows = <Widget>[];
    void addRow(IconData icon, String label, String value) {
      if (value.trim().isEmpty) return;
      if (rows.isNotEmpty) rows.add(const Divider(height: 1));
      rows.add(InfoRow(icon: icon, label: label, value: value));
    }

    addRow(Icons.qr_code_2_rounded, 'SKU', product.sku);
    addRow(
      Icons.shopping_bag_outlined,
      'Min. Order Qty',
      '${product.minimumOrderQuantity} units',
    );
    if (product.weight != null) {
      addRow(Icons.scale_outlined, 'Weight', '${product.weight} g');
    }
    if (product.dimensions != null) {
      final d = product.dimensions!;
      addRow(
        Icons.straighten_rounded,
        'Dimensions',
        '${d.width} × ${d.height} × ${d.depth} cm',
      );
    }
    addRow(
      Icons.verified_user_outlined,
      'Warranty',
      product.warrantyInformation,
    );
    addRow(
      Icons.local_shipping_outlined,
      'Shipping',
      product.shippingInformation,
    );
    addRow(
      Icons.assignment_return_outlined,
      'Return Policy',
      product.returnPolicy,
    );
    if (product.meta != null && product.meta!.barcode.isNotEmpty) {
      addRow(Icons.barcode_reader, 'Barcode', product.meta!.barcode);
    }
    return rows;
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/models/product.dart';
import '../bloc/cart_cubit.dart';
import 'quick_checkout_sheet.dart';

class ProductDetailBottomBar extends StatelessWidget {
  const ProductDetailBottomBar({super.key, required this.product});

  final Product product;

  @override
  Widget build(BuildContext context) {
    final isOutOfStock =
        product.stock <= 0 ||
        product.availabilityStatus.toLowerCase().contains('out');
    final cartCubit = context.watch<CartCubit?>();
    final inCartCount = cartCubit?.state.quantityFor(product.id) ?? 0;

    return Container(
      decoration: const BoxDecoration(
        color: Colors.white,
        border: Border(top: BorderSide(color: AppTheme.cardBorder)),
      ),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 16),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                onPressed: isOutOfStock
                    ? null
                    : () => _handleAddToCart(context, cartCubit),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.add_shopping_cart_rounded, size: 18),
                label: Text(
                  inCartCount > 0 ? 'Add ($inCartCount)' : 'Add to Cart',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: FilledButton.icon(
                onPressed: isOutOfStock
                    ? null
                    : () => showQuickCheckoutSheet(context, product),
                style: FilledButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 14),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.flash_on_rounded, size: 18),
                label: Text(
                  isOutOfStock ? 'Out of Stock' : 'Buy Now',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _handleAddToCart(BuildContext context, CartCubit? cartCubit) {
    cartCubit?.addToCart(product);
    final updatedCount = cartCubit?.state.quantityFor(product.id) ?? 1;
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('Added ${product.title} to cart ($updatedCount)'),
          behavior: SnackBarBehavior.floating,
        ),
      );
  }
}

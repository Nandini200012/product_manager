import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../data/models/product.dart';
import '../../data/repositories/product_repository.dart';
import '../bloc/product_detail_cubit.dart';
import '../widgets/product_detail_bottom_bar.dart';
import '../widgets/product_header_section.dart';
import '../widgets/product_image_gallery.dart';
import '../widgets/product_spec_section.dart';
import '../widgets/state_views.dart';

class ProductDetailScreen extends StatelessWidget {
  const ProductDetailScreen({
    super.key,
    required this.product,
    required this.repository,
  });

  final Product product;
  final ProductRepository repository;

  @override
  Widget build(BuildContext context) {
    return BlocProvider<ProductDetailCubit>(
      create: (_) =>
          ProductDetailCubit(repository: repository, initialProduct: product)
            ..refresh(),
      child: const _ProductDetailView(),
    );
  }
}

class _ProductDetailView extends StatelessWidget {
  const _ProductDetailView();

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<ProductDetailCubit, ProductDetailState>(
      builder: (context, state) {
        final product = state.product;
        return Scaffold(
          appBar: AppBar(
            title: Text(
              product.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
            actions: [
              if (state.isRefreshing)
                const Padding(
                  padding: EdgeInsets.only(right: 16),
                  child: Center(
                    child: SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                ),
            ],
          ),
          bottomNavigationBar: ProductDetailBottomBar(product: product),
          body: Column(
            children: [
              if (state.isFromCache)
                OfflineBanner(
                  onRetry: () => context.read<ProductDetailCubit>().refresh(),
                ),
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.only(bottom: 32),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ProductImageGallery(
                        productId: product.id,
                        images: product.galleryImages,
                      ),
                      Padding(
                        padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ProductHeaderSection(product: product),
                            const SizedBox(height: 24),
                            ProductSpecSection(product: product),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../data/datasources/product_remote_data_source.dart';
import '../../data/models/product.dart';
import '../bloc/product_list_bloc.dart';
import 'product_card.dart';
import 'state_views.dart';

class ProductListBody extends StatelessWidget {
  const ProductListBody({
    super.key,
    required this.state,
    required this.isGridView,
    required this.scrollController,
    required this.onRetry,
    required this.onRefresh,
    required this.onClearSearch,
    required this.onProductTap,
  });

  final ProductListState state;
  final bool isGridView;
  final ScrollController scrollController;
  final VoidCallback onRetry;
  final Future<void> Function() onRefresh;
  final VoidCallback onClearSearch;
  final ValueChanged<Product> onProductTap;

  @override
  Widget build(BuildContext context) {
    switch (state.status) {
      case ProductListStatus.initial:
      case ProductListStatus.loading:
        return const LoadingView();
      case ProductListStatus.error:
        return ErrorStateView(
          message: state.errorMessage ?? 'Unable to load products.',
          onRetry: onRetry,
        );
      case ProductListStatus.empty:
        final isSearching = state.searchQuery.isNotEmpty;
        return EmptyStateView(
          title: isSearching ? 'No matching products' : 'No products available',
          message: isSearching
              ? 'No items matched "${state.searchQuery}".'
              : 'Pull down or tap refresh to load products.',
          actionLabel: isSearching ? 'Clear search' : 'Refresh',
          onAction: isSearching ? onClearSearch : onRetry,
        );
      case ProductListStatus.loaded:
        return RefreshIndicator(
          onRefresh: onRefresh,
          child: CustomScrollView(
            controller: scrollController,
            physics: const AlwaysScrollableScrollPhysics(),
            slivers: [
              SliverToBoxAdapter(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
                  child: Row(
                    children: [
                      Expanded(
                        child: Text(
                          '${state.total} ${state.total == 1 ? 'product' : 'products'}',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: Theme.of(context).textTheme.bodySmall
                              ?.copyWith(
                                color: AppTheme.inkSecondary,
                                fontWeight: FontWeight.w600,
                              ),
                        ),
                      ),
                      if (state.sortOption != ProductSortOption.none) ...[
                        const SizedBox(width: 8),
                        Flexible(
                          child: Text(
                            state.sortOption.label,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            textAlign: TextAlign.end,
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontWeight: FontWeight.w600,
                                ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              if (isGridView) _buildGridSliver(context) else _buildListSliver(),
              if (state.isLoadingMore)
                const SliverToBoxAdapter(
                  child: Padding(
                    padding: EdgeInsets.symmetric(vertical: 16),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                ),
            ],
          ),
        );
    }
  }

  Widget _buildGridSliver(BuildContext context) {
    final screenWidth = MediaQuery.sizeOf(context).width;
    final crossAxisCount = screenWidth >= 600 ? 3 : 2;
    final aspectRatio = screenWidth < 360 ? 0.58 : 0.66;
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      sliver: SliverGrid(
        gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
          crossAxisCount: crossAxisCount,
          mainAxisSpacing: 12,
          crossAxisSpacing: 12,
          childAspectRatio: aspectRatio,
        ),
        delegate: SliverChildBuilderDelegate((context, index) {
          final product = state.products[index];
          return ProductCard(
            product: product,
            isGrid: true,
            onTap: () => onProductTap(product),
          );
        }, childCount: state.products.length),
      ),
    );
  }

  Widget _buildListSliver() {
    return SliverPadding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 24),
      sliver: SliverList.separated(
        itemCount: state.products.length,
        separatorBuilder: (_, _) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final product = state.products[index];
          return ProductCard(
            product: product,
            onTap: () => onProductTap(product),
          );
        },
      ),
    );
  }
}

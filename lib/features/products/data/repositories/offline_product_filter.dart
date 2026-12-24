import '../datasources/product_remote_data_source.dart';
import '../models/product.dart';
import 'product_results.dart';

ProductPageResult filterCachedProducts(
  List<Product> cached, {
  String? query,
  String? category,
  required ProductSortOption sort,
  DateTime? modifiedAfter,
  DateTime? modifiedBefore,
}) {
  var filtered = List<Product>.from(cached);
  final trimmedCategory = category?.trim().toLowerCase() ?? '';
  if (trimmedCategory.isNotEmpty) {
    filtered = filtered
        .where((product) => product.category.toLowerCase() == trimmedCategory)
        .toList();
  }

  final trimmedQuery = query?.trim().toLowerCase() ?? '';
  if (trimmedQuery.isNotEmpty) {
    filtered = filtered.where((product) {
      return product.title.toLowerCase().contains(trimmedQuery) ||
          product.category.toLowerCase().contains(trimmedQuery) ||
          (product.brand?.toLowerCase().contains(trimmedQuery) ?? false);
    }).toList();
  }

  if (modifiedAfter != null || modifiedBefore != null) {
    filtered = filtered.where((product) {
      final updatedAt = product.meta?.updatedAt;
      if (updatedAt == null) return false;
      if (modifiedAfter != null && updatedAt.isBefore(modifiedAfter)) {
        return false;
      }
      if (modifiedBefore != null && updatedAt.isAfter(modifiedBefore)) {
        return false;
      }
      return true;
    }).toList();
  }

  switch (sort) {
    case ProductSortOption.priceLowToHigh:
      filtered.sort((a, b) => a.price.compareTo(b.price));
    case ProductSortOption.priceHighToLow:
      filtered.sort((a, b) => b.price.compareTo(a.price));
    case ProductSortOption.ratingHighToLow:
      filtered.sort((a, b) => b.rating.compareTo(a.rating));
    case ProductSortOption.titleAsc:
      filtered.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    case ProductSortOption.none:
      filtered.sort((a, b) => a.id.compareTo(b.id));
  }

  return ProductPageResult(
    products: filtered,
    total: filtered.length,
    hasMore: false,
    isFromCache: true,
  );
}

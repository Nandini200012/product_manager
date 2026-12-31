import '../datasources/product_remote_data_source.dart';
import '../models/product.dart';

List<Product> applyProductFilters(
  List<Product> products, {
  String? query,
  required ProductSortOption sort,
}) {
  var filtered = List<Product>.from(products);

  final trimmedQuery = query?.trim().toLowerCase() ?? '';
  if (trimmedQuery.isNotEmpty) {
    filtered = filtered
        .where((product) => product.title.toLowerCase().contains(trimmedQuery))
        .toList();
  }

  switch (sort) {
    case ProductSortOption.priceLowToHigh:
      filtered.sort((a, b) => a.price.compareTo(b.price));
    case ProductSortOption.priceHighToLow:
      filtered.sort((a, b) => b.price.compareTo(a.price));
    case ProductSortOption.titleAsc:
      filtered.sort(
        (a, b) => a.title.toLowerCase().compareTo(b.title.toLowerCase()),
      );
    case ProductSortOption.none:
      filtered.sort((a, b) => a.id.compareTo(b.id));
  }

  return filtered;
}

import '../models/product.dart';

class ProductPageResult {
  const ProductPageResult({
    required this.products,
    required this.total,
    required this.hasMore,
    required this.isFromCache,
  });

  final List<Product> products;
  final int total;
  final bool hasMore;
  final bool isFromCache;
}

class ProductDetailResult {
  const ProductDetailResult({required this.product, required this.isFromCache});

  final Product product;
  final bool isFromCache;
}

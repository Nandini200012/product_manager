import 'package:equatable/equatable.dart';

import 'product.dart';

class ProductsResponse extends Equatable {
  const ProductsResponse({
    required this.products,
    required this.total,
    required this.skip,
    required this.limit,
  });

  final List<Product> products;
  final int total;
  final int skip;
  final int limit;

  bool get hasMore => skip + products.length < total;

  @override
  List<Object?> get props => [products, total, skip, limit];

  factory ProductsResponse.fromJson(Map<String, dynamic> json) {
    final rawProducts = (json['products'] as List<dynamic>? ?? <dynamic>[])
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();

    return ProductsResponse(
      products: rawProducts,
      total: (json['total'] as num?)?.toInt() ?? rawProducts.length,
      skip: (json['skip'] as num?)?.toInt() ?? 0,
      limit: (json['limit'] as num?)?.toInt() ?? rawProducts.length,
    );
  }

  Map<String, dynamic> toJson() => {
    'products': products.map((p) => p.toJson()).toList(),
    'total': total,
    'skip': skip,
    'limit': limit,
  };
}

import '../../../../core/error/exceptions.dart';
import '../datasources/product_local_data_source.dart';
import '../datasources/product_remote_data_source.dart';
import 'offline_product_filter.dart';
import 'product_results.dart';

export 'product_results.dart';

class ProductRepository {
  ProductRepository({
    required ProductRemoteDataSource remoteDataSource,
    required ProductLocalDataSource localDataSource,
  }) : _remoteDataSource = remoteDataSource,
       _localDataSource = localDataSource;

  final ProductRemoteDataSource _remoteDataSource;
  final ProductLocalDataSource _localDataSource;

  Future<ProductPageResult> getProducts({
    String? query,
    ProductSortOption sort = ProductSortOption.none,
  }) async {
    try {
      final products = await _remoteDataSource.getProducts();
      if (products.isNotEmpty) {
        await _localDataSource.cacheProducts(products);
      }
      return ProductPageResult(
        products: applyProductFilters(products, query: query, sort: sort),
        isFromCache: false,
      );
    } on NetworkException {
      return _fallbackToCachedProducts(query: query, sort: sort);
    }
  }

  Future<ProductDetailResult> getProductById(int id) async {
    try {
      final product = await _remoteDataSource.getProductById(id);
      await _localDataSource.cacheProduct(product);
      return ProductDetailResult(product: product, isFromCache: false);
    } on NetworkException {
      return _fallbackToCachedDetail(id);
    }
  }

  Future<ProductDetailResult> _fallbackToCachedDetail(int id) async {
    final cached = await _localDataSource.getCachedProductById(id);
    if (cached != null) {
      return ProductDetailResult(product: cached, isFromCache: true);
    }
    throw const NetworkException(
      'Unable to load product details. Check your internet connection.',
    );
  }

  Future<ProductPageResult> _fallbackToCachedProducts({
    String? query,
    required ProductSortOption sort,
  }) async {
    final cached = await _localDataSource.getCachedProducts();
    if (cached.isEmpty) {
      throw const NetworkException(
        'Unable to load products. Check your internet connection and try again.',
      );
    }

    return ProductPageResult(
      products: applyProductFilters(cached, query: query, sort: sort),
      isFromCache: true,
    );
  }
}

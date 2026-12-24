import '../../../../core/error/exceptions.dart';
import '../datasources/product_local_data_source.dart';
import '../datasources/product_remote_data_source.dart';
import '../models/product_category.dart';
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
    int limit = 20,
    int skip = 0,
    String? query,
    String? category,
    ProductSortOption sort = ProductSortOption.none,
    DateTime? modifiedAfter,
    DateTime? modifiedBefore,
  }) async {
    try {
      final response = await _remoteDataSource.getProducts(
        limit: limit,
        skip: skip,
        query: query,
        category: category,
        sort: sort,
        modifiedAfter: modifiedAfter,
        modifiedBefore: modifiedBefore,
      );

      if (response.products.isNotEmpty) {
        await _localDataSource.cacheProducts(response.products);
      }

      return ProductPageResult(
        products: response.products,
        total: response.total,
        hasMore: response.hasMore,
        isFromCache: false,
      );
    } on NetworkException {
      return _fallbackToCachedProducts(
        query: query,
        category: category,
        sort: sort,
        modifiedAfter: modifiedAfter,
        modifiedBefore: modifiedBefore,
      );
    } on ApiException {
      return _fallbackToCachedProducts(
        query: query,
        category: category,
        sort: sort,
        modifiedAfter: modifiedAfter,
        modifiedBefore: modifiedBefore,
      );
    }
  }

  Future<List<ProductCategory>> getCategories() async {
    try {
      final categories = await _remoteDataSource.getCategories();
      if (categories.isNotEmpty) {
        await _localDataSource.cacheCategories(categories);
      }
      return categories;
    } on NetworkException {
      return _localDataSource.getCachedCategories();
    } on ApiException {
      return _localDataSource.getCachedCategories();
    }
  }

  Future<List<String>> getCategoryList() async {
    try {
      return await _remoteDataSource.getCategoryList();
    } on NetworkException {
      final cached = await _localDataSource.getCachedCategories();
      return cached.map((category) => category.slug).toList();
    } on ApiException {
      final cached = await _localDataSource.getCachedCategories();
      return cached.map((category) => category.slug).toList();
    }
  }

  Future<ProductDetailResult> getProductById(int id) async {
    try {
      final product = await _remoteDataSource.getProductById(id);
      await _localDataSource.cacheProduct(product);
      return ProductDetailResult(product: product, isFromCache: false);
    } on NetworkException {
      return _fallbackToCachedDetail(id);
    } on ApiException {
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
    String? category,
    required ProductSortOption sort,
    DateTime? modifiedAfter,
    DateTime? modifiedBefore,
  }) async {
    final cached = await _localDataSource.getCachedProducts();
    if (cached.isEmpty) {
      throw const NetworkException(
        'Unable to load products. Check your internet connection and try again.',
      );
    }

    return filterCachedProducts(
      cached,
      query: query,
      category: category,
      sort: sort,
      modifiedAfter: modifiedAfter,
      modifiedBefore: modifiedBefore,
    );
  }
}

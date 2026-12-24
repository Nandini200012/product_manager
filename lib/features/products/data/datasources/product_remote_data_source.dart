import '../../../../core/network/api_client.dart';
import '../models/product.dart';
import '../models/product_category.dart';

enum ProductSortOption {
  none(label: 'Default', sortBy: null, order: null),
  priceLowToHigh(label: 'Price: Low to High', sortBy: 'price', order: 'asc'),
  priceHighToLow(label: 'Price: High to Low', sortBy: 'price', order: 'desc'),
  ratingHighToLow(label: 'Top Rated', sortBy: 'rating', order: 'desc'),
  titleAsc(label: 'Title: A–Z', sortBy: 'title', order: 'asc');

  const ProductSortOption({
    required this.label,
    required this.sortBy,
    required this.order,
  });

  final String label;
  final String? sortBy;
  final String? order;
}

abstract class ProductRemoteDataSource {
  Future<ProductsResponse> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
    String? category,
    ProductSortOption sort = ProductSortOption.none,
    DateTime? modifiedAfter,
    DateTime? modifiedBefore,
  });

  Future<Product> getProductById(int id);

  Future<List<ProductCategory>> getCategories();

  Future<List<String>> getCategoryList();
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  ProductRemoteDataSourceImpl({
    required ApiClient apiClient,
    this.baseUrl = 'https://dummyjson.com',
  }) : _apiClient = apiClient;

  final ApiClient _apiClient;
  final String baseUrl;

  @override
  Future<ProductsResponse> getProducts({
    int limit = 20,
    int skip = 0,
    String? query,
    String? category,
    ProductSortOption sort = ProductSortOption.none,
    DateTime? modifiedAfter,
    DateTime? modifiedBefore,
  }) async {
    final trimmedQuery = query?.trim() ?? '';
    final trimmedCategory = category?.trim() ?? '';
    final isSearch = trimmedQuery.isNotEmpty;

    final queryParams = <String, String>{
      'limit': limit.toString(),
      'skip': skip.toString(),
      if (isSearch) 'q': trimmedQuery,
      if (sort.sortBy != null && sort.order != null) ...{
        'sortBy': sort.sortBy!,
        'order': sort.order!,
      },
      if (modifiedAfter != null)
        'modifiedAfter': modifiedAfter.toUtc().toIso8601String(),
      if (modifiedBefore != null)
        'modifiedBefore': modifiedBefore.toUtc().toIso8601String(),
    };

    final String path;
    if (isSearch) {
      path = '/products/search';
    } else if (trimmedCategory.isNotEmpty) {
      path = '/products/category/${Uri.encodeComponent(trimmedCategory)}';
    } else {
      path = '/products';
    }

    final uri = Uri.parse(
      '$baseUrl$path',
    ).replace(queryParameters: queryParams);
    final json = await _apiClient.getJson(uri);
    return ProductsResponse.fromJson(json);
  }

  @override
  Future<Product> getProductById(int id) async {
    final uri = Uri.parse('$baseUrl/products/$id');
    final json = await _apiClient.getJson(uri);
    return Product.fromJson(json);
  }

  @override
  Future<List<ProductCategory>> getCategories() async {
    final uri = Uri.parse('$baseUrl/products/categories');
    final jsonList = await _apiClient.getJsonList(uri);
    return jsonList
        .whereType<Map<String, dynamic>>()
        .map(ProductCategory.fromJson)
        .toList();
  }

  @override
  Future<List<String>> getCategoryList() async {
    final uri = Uri.parse('$baseUrl/products/category-list');
    final jsonList = await _apiClient.getJsonList(uri);
    return jsonList.map((item) => item.toString()).toList();
  }
}

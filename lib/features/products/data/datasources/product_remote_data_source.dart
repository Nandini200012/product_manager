import '../../../../core/network/api_client.dart';
import '../models/product.dart';

enum ProductSortOption {
  none(label: 'Default'),
  priceLowToHigh(label: 'Price: Low to High'),
  priceHighToLow(label: 'Price: High to Low'),
  titleAsc(label: 'Title: A–Z');

  const ProductSortOption({required this.label});

  final String label;
}

abstract class ProductRemoteDataSource {
  Future<List<Product>> getProducts();

  Future<Product> getProductById(int id);
}

class ProductRemoteDataSourceImpl implements ProductRemoteDataSource {
  ProductRemoteDataSourceImpl({
    required ApiClient apiClient,
    this.baseUrl = 'https://fakestoreapi.com',
  }) : _apiClient = apiClient;

  final ApiClient _apiClient;
  final String baseUrl;

  @override
  Future<List<Product>> getProducts() async {
    final uri = Uri.parse('$baseUrl/products');
    final jsonList = await _apiClient.getJsonList(uri);
    return jsonList
        .whereType<Map<String, dynamic>>()
        .map(Product.fromJson)
        .toList();
  }

  @override
  Future<Product> getProductById(int id) async {
    final uri = Uri.parse('$baseUrl/products/$id');
    final json = await _apiClient.getJson(uri);
    return Product.fromJson(json);
  }
}

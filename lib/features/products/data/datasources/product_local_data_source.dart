import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/product.dart';
import '../models/product_category.dart';

abstract class ProductLocalDataSource {
  Future<void> cacheProducts(List<Product> products);
  Future<List<Product>> getCachedProducts();
  Future<void> cacheProduct(Product product);
  Future<Product?> getCachedProductById(int id);
  Future<void> cacheCategories(List<ProductCategory> categories);
  Future<List<ProductCategory>> getCachedCategories();
}

class ProductLocalDataSourceImpl implements ProductLocalDataSource {
  ProductLocalDataSourceImpl({required SharedPreferences preferences})
    : _preferences = preferences;

  static const String _productsCacheKey = 'cached_products_v1';
  static const String _productDetailPrefix = 'cached_product_detail_v1_';
  static const String _categoriesCacheKey = 'cached_categories_v1';

  final SharedPreferences _preferences;

  @override
  Future<void> cacheProducts(List<Product> products) async {
    final existing = await getCachedProducts();
    final mergedById = <int, Product>{
      for (final product in existing) product.id: product,
      for (final product in products) product.id: product,
    };

    final encoded = jsonEncode(
      mergedById.values.map((product) => product.toJson()).toList(),
    );
    await _preferences.setString(_productsCacheKey, encoded);
  }

  @override
  Future<List<Product>> getCachedProducts() async {
    final raw = _preferences.getString(_productsCacheKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(Product.fromJson)
          .toList();
    } on FormatException {
      return const [];
    }
  }

  @override
  Future<void> cacheProduct(Product product) async {
    final encoded = jsonEncode(product.toJson());
    await _preferences.setString('$_productDetailPrefix${product.id}', encoded);
  }

  @override
  Future<Product?> getCachedProductById(int id) async {
    final raw = _preferences.getString('$_productDetailPrefix$id');
    if (raw != null && raw.isNotEmpty) {
      try {
        final decoded = jsonDecode(raw);
        if (decoded is Map<String, dynamic>) {
          return Product.fromJson(decoded);
        }
      } on FormatException {
        await _preferences.remove('$_productDetailPrefix$id');
      }
    }

    final cachedList = await getCachedProducts();
    for (final product in cachedList) {
      if (product.id == id) return product;
    }
    return null;
  }

  @override
  Future<void> cacheCategories(List<ProductCategory> categories) async {
    final encoded = jsonEncode(categories.map((c) => c.toJson()).toList());
    await _preferences.setString(_categoriesCacheKey, encoded);
  }

  @override
  Future<List<ProductCategory>> getCachedCategories() async {
    final raw = _preferences.getString(_categoriesCacheKey);
    if (raw == null || raw.isEmpty) return const [];

    try {
      final decoded = jsonDecode(raw);
      if (decoded is! List<dynamic>) return const [];
      return decoded
          .whereType<Map<String, dynamic>>()
          .map(ProductCategory.fromJson)
          .toList();
    } on FormatException {
      return const [];
    }
  }
}

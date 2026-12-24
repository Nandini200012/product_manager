import 'package:flutter_test/flutter_test.dart';
import 'package:test_ecom/features/products/data/models/product.dart';
import 'package:test_ecom/features/products/data/models/product_category.dart';

import '../fixtures/product_fixtures.dart';

void main() {
  group('Product model', () {
    test('parses full DummyJSON product payload and serializes back', () {
      final json = sampleProductJson(
        id: 42,
        title: 'Wireless Headphones',
        category: 'mobile-accessories',
        price: 100.0,
        discountPercentage: 15.0,
        rating: 4.5,
        stock: 25,
        brand: 'SoundCore',
      );

      final product = Product.fromJson(json);

      expect(product.id, 42);
      expect(product.title, 'Wireless Headphones');
      expect(product.formattedCategory, 'Mobile Accessories');
      expect(product.discountedPrice, closeTo(85.0, 0.001));
      expect(product.dimensions?.width, 23.17);
      expect(product.reviews, hasLength(1));
      expect(product.reviews.first.reviewerName, 'Scarlett Wright');
      expect(product.meta?.barcode, '9164035109868');

      final roundTrip = Product.fromJson(product.toJson());
      expect(roundTrip.id, product.id);
      expect(roundTrip.title, product.title);
      expect(roundTrip.reviews.length, product.reviews.length);
    });

    test('galleryImages deduplicates images and falls back to thumbnail', () {
      final product = Product.fromJson({
        ...sampleProductJson(),
        'thumbnail': 'https://example.com/thumb.png',
        'images': [
          'https://example.com/1.png',
          'https://example.com/thumb.png',
          '',
        ],
      });

      expect(product.galleryImages, [
        'https://example.com/1.png',
        'https://example.com/thumb.png',
      ]);
    });

    test('ProductsResponse computes hasMore accurately', () {
      final response = ProductsResponse.fromJson({
        'products': [sampleProductJson(id: 1), sampleProductJson(id: 2)],
        'total': 10,
        'skip': 0,
        'limit': 2,
      });

      expect(response.products, hasLength(2));
      expect(response.hasMore, isTrue);

      final lastPage = ProductsResponse.fromJson({
        'products': [sampleProductJson(id: 9), sampleProductJson(id: 10)],
        'total': 10,
        'skip': 8,
        'limit': 2,
      });

      expect(lastPage.hasMore, isFalse);
    });

    test('ProductCategory parses slug, name, and url', () {
      final category = ProductCategory.fromJson({
        'slug': 'beauty',
        'name': 'Beauty',
        'url': 'https://dummyjson.com/products/category/beauty',
      });

      expect(category.slug, 'beauty');
      expect(category.name, 'Beauty');
      expect(category.toJson()['slug'], 'beauty');
    });
  });
}

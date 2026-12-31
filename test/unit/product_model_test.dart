import 'package:flutter_test/flutter_test.dart';
import 'package:test_ecom/features/products/data/models/product.dart';

import '../fixtures/product_fixtures.dart';

void main() {
  group('Product model', () {
    test('parses FakeStore JSON payload and serializes back', () {
      final json = sampleProductJson(
        id: 1,
        title: 'Solid Gold Petite Micropave',
        price: 168,
        description: 'Satisfaction guaranteed.',
        category: 'jewelery',
        image:
            'https://fakestoreapi.com/img/61sbMiUnoGL._AC_UL640_QL65_ML3_.jpg',
      );

      final product = Product.fromJson(json);

      expect(product.id, 1);
      expect(product.title, 'Solid Gold Petite Micropave');
      expect(product.price, 168.0);
      expect(product.description, 'Satisfaction guaranteed.');
      expect(product.category, 'jewelery');
      expect(
        product.image,
        'https://fakestoreapi.com/img/61sbMiUnoGL._AC_UL640_QL65_ML3_.jpg',
      );

      final roundTrip = Product.fromJson(product.toJson());
      expect(roundTrip, product);
    });

    test('handles missing or null fields safely', () {
      final product = Product.fromJson(const {'id': 5});

      expect(product.id, 5);
      expect(product.title, '');
      expect(product.price, 0.0);
      expect(product.description, '');
      expect(product.category, '');
      expect(product.image, '');
    });
  });
}

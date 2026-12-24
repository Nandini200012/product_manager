import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/core/error/exceptions.dart';
import 'package:test_ecom/features/products/data/datasources/product_local_data_source.dart';
import 'package:test_ecom/features/products/data/datasources/product_remote_data_source.dart';
import 'package:test_ecom/features/products/data/models/product.dart';
import 'package:test_ecom/features/products/data/repositories/product_repository.dart';

import '../fixtures/product_fixtures.dart';

class MockRemoteDataSource extends Mock implements ProductRemoteDataSource {}

class MockLocalDataSource extends Mock implements ProductLocalDataSource {}

void main() {
  late MockRemoteDataSource remote;
  late MockLocalDataSource local;
  late ProductRepository repository;

  setUp(() {
    remote = MockRemoteDataSource();
    local = MockLocalDataSource();
    repository = ProductRepository(
      remoteDataSource: remote,
      localDataSource: local,
    );
  });

  group('ProductRepository.getProducts', () {
    test('returns remote products and caches them when online', () async {
      final products = [
        sampleProduct(id: 1, title: 'Mascara'),
        sampleProduct(id: 2, title: 'Lipstick'),
      ];
      when(
        () => remote.getProducts(
          limit: 20,
          skip: 0,
          query: null,
          sort: ProductSortOption.none,
        ),
      ).thenAnswer(
        (_) async =>
            ProductsResponse(products: products, total: 2, skip: 0, limit: 20),
      );
      when(() => local.cacheProducts(products)).thenAnswer((_) async {});

      final result = await repository.getProducts();

      expect(result.isFromCache, isFalse);
      expect(result.products, hasLength(2));
      verify(() => local.cacheProducts(products)).called(1);
    });

    test('falls back to cached products when offline', () async {
      final cached = [
        sampleProduct(id: 1, title: 'Mascara'),
        sampleProduct(
          id: 2,
          title: 'Phone Case',
          category: 'mobile-accessories',
        ),
      ];
      when(
        () => remote.getProducts(
          limit: 20,
          skip: 0,
          query: 'phone',
          sort: ProductSortOption.none,
        ),
      ).thenThrow(const NetworkException());
      when(() => local.getCachedProducts()).thenAnswer((_) async => cached);

      final result = await repository.getProducts(query: 'phone');

      expect(result.isFromCache, isTrue);
      expect(result.hasMore, isFalse);
      expect(result.products, hasLength(1));
      expect(result.products.first.title, 'Phone Case');
    });

    test('rethrows NetworkException when offline and cache is empty', () async {
      when(
        () => remote.getProducts(
          limit: 20,
          skip: 0,
          query: null,
          sort: ProductSortOption.none,
        ),
      ).thenThrow(const NetworkException());
      when(() => local.getCachedProducts()).thenAnswer((_) async => const []);

      expect(() => repository.getProducts(), throwsA(isA<NetworkException>()));
    });

    test(
      'filters cached products by modifiedAfter and modifiedBefore when offline',
      () async {
        final after = DateTime.utc(2026, 6, 1);
        final before = DateTime.utc(2026, 8, 1);
        final cached = [
          sampleProduct(id: 1, title: 'Old', updatedAt: '2025-01-10T00:00:00Z'),
          sampleProduct(
            id: 2,
            title: 'In Range',
            updatedAt: '2026-07-15T12:00:00Z',
          ),
        ];
        when(
          () => remote.getProducts(
            limit: 20,
            skip: 0,
            query: null,
            sort: ProductSortOption.none,
            modifiedAfter: after,
            modifiedBefore: before,
          ),
        ).thenThrow(const NetworkException());
        when(() => local.getCachedProducts()).thenAnswer((_) async => cached);

        final result = await repository.getProducts(
          modifiedAfter: after,
          modifiedBefore: before,
        );

        expect(result.isFromCache, isTrue);
        expect(result.products, hasLength(1));
        expect(result.products.first.title, 'In Range');
      },
    );
  });
}

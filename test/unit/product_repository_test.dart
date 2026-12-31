import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/core/error/exceptions.dart';
import 'package:test_ecom/features/products/data/datasources/product_local_data_source.dart';
import 'package:test_ecom/features/products/data/datasources/product_remote_data_source.dart';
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

  group('ProductRepository', () {
    test('returns remote products and caches them when online', () async {
      final products = [
        sampleProduct(id: 1, title: 'Backpack'),
        sampleProduct(id: 2, title: 'T-Shirt'),
      ];
      when(() => remote.getProducts()).thenAnswer((_) async => products);
      when(() => local.cacheProducts(products)).thenAnswer((_) async {});

      final result = await repository.getProducts();

      expect(result.isFromCache, isFalse);
      expect(result.products, hasLength(2));
      verify(() => local.cacheProducts(products)).called(1);
    });

    test(
      'falls back to cached products and filters by query when offline',
      () async {
        final cached = [
          sampleProduct(id: 1, title: 'Backpack'),
          sampleProduct(id: 2, title: 'Gold Ring'),
        ];
        when(() => remote.getProducts()).thenThrow(const NetworkException());
        when(() => local.getCachedProducts()).thenAnswer((_) async => cached);

        final result = await repository.getProducts(query: 'ring');

        expect(result.isFromCache, isTrue);
        expect(result.products, hasLength(1));
        expect(result.products.first.title, 'Gold Ring');
      },
    );

    test('rethrows NetworkException when offline and cache is empty', () async {
      when(() => remote.getProducts()).thenThrow(const NetworkException());
      when(() => local.getCachedProducts()).thenAnswer((_) async => const []);

      expect(() => repository.getProducts(), throwsA(isA<NetworkException>()));
    });

    test(
      'getProductById caches product on success and falls back offline',
      () async {
        final product = sampleProduct(id: 5, title: 'Bracelet');
        when(() => remote.getProductById(5)).thenAnswer((_) async => product);
        when(() => local.cacheProduct(product)).thenAnswer((_) async {});

        final online = await repository.getProductById(5);
        expect(online.isFromCache, isFalse);
        expect(online.product.id, 5);
        verify(() => local.cacheProduct(product)).called(1);

        when(
          () => remote.getProductById(5),
        ).thenThrow(const NetworkException());
        when(
          () => local.getCachedProductById(5),
        ).thenAnswer((_) async => product);

        final offline = await repository.getProductById(5);
        expect(offline.isFromCache, isTrue);
        expect(offline.product.id, 5);
      },
    );
  });
}

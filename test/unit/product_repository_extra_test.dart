import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/core/error/exceptions.dart';
import 'package:test_ecom/features/products/data/datasources/product_local_data_source.dart';
import 'package:test_ecom/features/products/data/datasources/product_remote_data_source.dart';
import 'package:test_ecom/features/products/data/models/product_category.dart';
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

  test(
    'getCategories caches remote categories and falls back offline',
    () async {
      const categories = [
        ProductCategory(
          slug: 'beauty',
          name: 'Beauty',
          url: 'https://dummyjson.com/products/category/beauty',
        ),
      ];
      when(() => remote.getCategories()).thenAnswer((_) async => categories);
      when(() => local.cacheCategories(categories)).thenAnswer((_) async {});

      final online = await repository.getCategories();
      expect(online, hasLength(1));
      verify(() => local.cacheCategories(categories)).called(1);

      when(() => remote.getCategories()).thenThrow(const NetworkException());
      when(
        () => local.getCachedCategories(),
      ).thenAnswer((_) async => categories);

      final offline = await repository.getCategories();
      expect(offline, hasLength(1));
      expect(offline.first.slug, 'beauty');
    },
  );

  test(
    'getCategoryList returns slugs online and falls back to cache offline',
    () async {
      when(
        () => remote.getCategoryList(),
      ).thenAnswer((_) async => ['beauty', 'fragrances']);

      final online = await repository.getCategoryList();
      expect(online, ['beauty', 'fragrances']);

      when(() => remote.getCategoryList()).thenThrow(const NetworkException());
      when(() => local.getCachedCategories()).thenAnswer(
        (_) async => const [
          ProductCategory(slug: 'beauty', name: 'Beauty', url: ''),
        ],
      );

      final offline = await repository.getCategoryList();
      expect(offline, ['beauty']);
    },
  );

  test(
    'getProductById caches product on success and falls back when offline',
    () async {
      final product = sampleProduct(id: 5, title: 'Serum');
      when(() => remote.getProductById(5)).thenAnswer((_) async => product);
      when(() => local.cacheProduct(product)).thenAnswer((_) async {});

      final onlineResult = await repository.getProductById(5);
      expect(onlineResult.isFromCache, isFalse);
      expect(onlineResult.product.id, 5);
      verify(() => local.cacheProduct(product)).called(1);

      when(() => remote.getProductById(5)).thenThrow(const NetworkException());
      when(
        () => local.getCachedProductById(5),
      ).thenAnswer((_) async => product);

      final offlineResult = await repository.getProductById(5);
      expect(offlineResult.isFromCache, isTrue);
      expect(offlineResult.product.id, 5);
    },
  );
}

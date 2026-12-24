import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/core/error/exceptions.dart';
import 'package:test_ecom/features/products/data/datasources/product_remote_data_source.dart';
import 'package:test_ecom/features/products/data/models/product_category.dart';
import 'package:test_ecom/features/products/data/repositories/product_repository.dart';
import 'package:test_ecom/features/products/presentation/bloc/product_list_bloc.dart';

import '../fixtures/product_fixtures.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository repository;

  setUp(() {
    repository = MockProductRepository();
    when(() => repository.getCategories()).thenAnswer((_) async => const []);
  });

  blocTest<ProductListBloc, ProductListState>(
    'emits loading then loaded and appends on ProductListLoadMore',
    build: () {
      when(
        () => repository.getProducts(
          limit: 2,
          skip: 0,
          query: '',
          category: null,
          sort: ProductSortOption.none,
        ),
      ).thenAnswer(
        (_) async => ProductPageResult(
          products: [sampleProduct(id: 1), sampleProduct(id: 2)],
          total: 3,
          hasMore: true,
          isFromCache: false,
        ),
      );
      when(
        () => repository.getProducts(
          limit: 2,
          skip: 2,
          query: '',
          category: null,
          sort: ProductSortOption.none,
        ),
      ).thenAnswer(
        (_) async => ProductPageResult(
          products: [sampleProduct(id: 3)],
          total: 3,
          hasMore: false,
          isFromCache: false,
        ),
      );
      return ProductListBloc(repository: repository, pageSize: 2);
    },
    act: (bloc) async {
      bloc.add(const ProductListLoadInitial());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ProductListLoadMore());
    },
    expect: () => [
      const ProductListState(status: ProductListStatus.loading),
      ProductListState(
        status: ProductListStatus.loaded,
        products: [sampleProduct(id: 1), sampleProduct(id: 2)],
        categories: const [
          ProductCategory(slug: 'beauty', name: 'Beauty', url: ''),
        ],
        total: 3,
        hasMore: true,
      ),
      ProductListState(
        status: ProductListStatus.loaded,
        products: [sampleProduct(id: 1), sampleProduct(id: 2)],
        categories: const [
          ProductCategory(slug: 'beauty', name: 'Beauty', url: ''),
        ],
        total: 3,
        hasMore: true,
        isLoadingMore: true,
      ),
      ProductListState(
        status: ProductListStatus.loaded,
        products: [
          sampleProduct(id: 1),
          sampleProduct(id: 2),
          sampleProduct(id: 3),
        ],
        categories: const [
          ProductCategory(slug: 'beauty', name: 'Beauty', url: ''),
        ],
        total: 3,
        hasMore: false,
      ),
    ],
  );

  blocTest<ProductListBloc, ProductListState>(
    'emits error on failure and recovers on ProductListRetried',
    build: () {
      var shouldFail = true;
      when(
        () => repository.getProducts(
          limit: 2,
          skip: 0,
          query: '',
          category: null,
          sort: ProductSortOption.none,
        ),
      ).thenAnswer((_) async {
        if (shouldFail) {
          shouldFail = false;
          throw const NetworkException('No connection');
        }
        return ProductPageResult(
          products: [sampleProduct(id: 1)],
          total: 1,
          hasMore: false,
          isFromCache: false,
        );
      });
      return ProductListBloc(repository: repository, pageSize: 2);
    },
    act: (bloc) async {
      bloc.add(const ProductListLoadInitial());
      await Future<void>.delayed(Duration.zero);
      bloc.add(const ProductListRetried());
    },
    expect: () => [
      const ProductListState(status: ProductListStatus.loading),
      const ProductListState(
        status: ProductListStatus.error,
        errorMessage: 'No connection',
      ),
      const ProductListState(status: ProductListStatus.loading),
      ProductListState(
        status: ProductListStatus.loaded,
        products: [sampleProduct(id: 1)],
        categories: const [
          ProductCategory(slug: 'beauty', name: 'Beauty', url: ''),
        ],
        total: 1,
      ),
    ],
  );
}

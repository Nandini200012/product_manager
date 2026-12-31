import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/core/error/exceptions.dart';
import 'package:test_ecom/features/products/data/datasources/product_remote_data_source.dart';
import 'package:test_ecom/features/products/data/repositories/product_repository.dart';
import 'package:test_ecom/features/products/presentation/bloc/product_list_bloc.dart';

import '../fixtures/product_fixtures.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  late MockProductRepository repository;

  setUp(() {
    repository = MockProductRepository();
  });

  blocTest<ProductListBloc, ProductListState>(
    'emits loading then loaded on ProductListLoadInitial',
    build: () {
      when(
        () => repository.getProducts(query: '', sort: ProductSortOption.none),
      ).thenAnswer(
        (_) async => ProductPageResult(
          products: [sampleProduct(id: 1), sampleProduct(id: 2)],
          isFromCache: false,
        ),
      );
      return ProductListBloc(repository: repository);
    },
    act: (bloc) => bloc.add(const ProductListLoadInitial()),
    expect: () => [
      const ProductListState(status: ProductListStatus.loading),
      ProductListState(
        status: ProductListStatus.loaded,
        products: [sampleProduct(id: 1), sampleProduct(id: 2)],
      ),
    ],
  );

  blocTest<ProductListBloc, ProductListState>(
    'emits empty when no products returned',
    build: () {
      when(
        () => repository.getProducts(query: '', sort: ProductSortOption.none),
      ).thenAnswer(
        (_) async => const ProductPageResult(products: [], isFromCache: false),
      );
      return ProductListBloc(repository: repository);
    },
    act: (bloc) => bloc.add(const ProductListLoadInitial()),
    expect: () => [
      const ProductListState(status: ProductListStatus.loading),
      const ProductListState(status: ProductListStatus.empty),
    ],
  );

  blocTest<ProductListBloc, ProductListState>(
    'emits error on failure and recovers on ProductListRetried',
    build: () {
      var shouldFail = true;
      when(
        () => repository.getProducts(query: '', sort: ProductSortOption.none),
      ).thenAnswer((_) async {
        if (shouldFail) {
          shouldFail = false;
          throw const NetworkException('No connection');
        }
        return ProductPageResult(
          products: [sampleProduct(id: 1)],
          isFromCache: false,
        );
      });
      return ProductListBloc(repository: repository);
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
      ),
    ],
  );

  blocTest<ProductListBloc, ProductListState>(
    'sorts products on ProductListSortChanged',
    build: () {
      when(
        () => repository.getProducts(
          query: '',
          sort: ProductSortOption.priceLowToHigh,
        ),
      ).thenAnswer(
        (_) async => ProductPageResult(
          products: [sampleProduct(id: 2, price: 15.0)],
          isFromCache: false,
        ),
      );
      return ProductListBloc(repository: repository);
    },
    act: (bloc) => bloc.add(
      const ProductListSortChanged(ProductSortOption.priceLowToHigh),
    ),
    expect: () => [
      const ProductListState(
        status: ProductListStatus.loading,
        sortOption: ProductSortOption.priceLowToHigh,
      ),
      ProductListState(
        status: ProductListStatus.loaded,
        sortOption: ProductSortOption.priceLowToHigh,
        products: [sampleProduct(id: 2, price: 15.0)],
      ),
    ],
  );
}

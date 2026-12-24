import 'package:bloc_test/bloc_test.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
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
    'emits empty when no products returned',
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
        (_) async => const ProductPageResult(
          products: [],
          total: 0,
          hasMore: false,
          isFromCache: false,
        ),
      );
      return ProductListBloc(repository: repository, pageSize: 2);
    },
    act: (bloc) => bloc.add(const ProductListLoadInitial()),
    expect: () => [
      const ProductListState(status: ProductListStatus.loading),
      const ProductListState(status: ProductListStatus.empty),
    ],
  );

  blocTest<ProductListBloc, ProductListState>(
    'selects category and loads matching products',
    build: () {
      const categories = [
        ProductCategory(slug: 'beauty', name: 'Beauty', url: ''),
      ];
      when(
        () => repository.getCategories(),
      ).thenAnswer((_) async => categories);
      when(
        () => repository.getProducts(
          limit: 2,
          skip: 0,
          query: '',
          category: 'beauty',
          sort: ProductSortOption.none,
        ),
      ).thenAnswer(
        (_) async => ProductPageResult(
          products: [sampleProduct(id: 1, category: 'beauty')],
          total: 1,
          hasMore: false,
          isFromCache: false,
        ),
      );
      return ProductListBloc(repository: repository, pageSize: 2);
    },
    act: (bloc) => bloc.add(const ProductListCategorySelected('beauty')),
    expect: () => [
      const ProductListState(
        status: ProductListStatus.loading,
        selectedCategory: 'beauty',
      ),
      ProductListState(
        status: ProductListStatus.loaded,
        selectedCategory: 'beauty',
        products: [sampleProduct(id: 1, category: 'beauty')],
        total: 1,
      ),
    ],
  );
}

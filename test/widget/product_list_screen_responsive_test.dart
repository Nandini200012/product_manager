import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/features/products/data/datasources/product_remote_data_source.dart';
import 'package:test_ecom/features/products/data/repositories/product_repository.dart';
import 'package:test_ecom/features/products/presentation/bloc/product_list_bloc.dart';
import 'package:test_ecom/features/products/presentation/screens/product_list_screen.dart';

import '../fixtures/product_fixtures.dart';

class MockProductRepository extends Mock implements ProductRepository {}

Widget _buildTestApp(MockProductRepository repository) {
  return RepositoryProvider<ProductRepository>.value(
    value: repository,
    child: BlocProvider<ProductListBloc>(
      create: (_) => ProductListBloc(repository: repository),
      child: const MaterialApp(home: ProductListScreen()),
    ),
  );
}

void main() {
  late MockProductRepository repository;

  setUpAll(() => registerFallbackValue(ProductSortOption.none));

  setUp(() {
    repository = MockProductRepository();
    when(() => repository.getCategories()).thenAnswer((_) async => const []);
  });

  testWidgets('shows empty state when no products are returned', (
    tester,
  ) async {
    when(
      () => repository.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
        query: any(named: 'query'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async => const ProductPageResult(
        products: [],
        total: 0,
        hasMore: false,
        isFromCache: false,
      ),
    );

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('No products available'), findsOneWidget);
  });

  testWidgets('renders list and grid without overflow on 320px mobile width', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(320, 568);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    when(
      () => repository.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
        query: any(named: 'query'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async => ProductPageResult(
        products: [
          sampleProduct(
            id: 1,
            title: 'Very Long Product Title For Narrow Mobile Screen Test',
            price: 1299.99,
            discountPercentage: 25.0,
          ),
        ],
        total: 1,
        hasMore: false,
        isFromCache: false,
      ),
    );

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);

    await tester.tap(find.byIcon(Icons.grid_view_rounded));
    await tester.pumpAndSettle();
    expect(tester.takeException(), isNull);
  });
}

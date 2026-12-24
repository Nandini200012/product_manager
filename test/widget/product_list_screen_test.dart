import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/core/error/exceptions.dart';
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

  testWidgets('shows loading indicator then renders product cards', (
    tester,
  ) async {
    final completer = Completer<ProductPageResult>();
    when(
      () => repository.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
        query: any(named: 'query'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer((_) => completer.future);

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pump();
    expect(find.byType(CircularProgressIndicator), findsOneWidget);

    completer.complete(
      ProductPageResult(
        products: [
          sampleProduct(
            id: 1,
            title: 'Essence Mascara',
            category: 'beauty',
            price: 10.0,
            discountPercentage: 10.0,
            rating: 4.9,
          ),
        ],
        total: 1,
        hasMore: false,
        isFromCache: false,
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Essence Mascara'), findsOneWidget);
    expect(find.text('BEAUTY'), findsOneWidget);
    expect(find.text('\$9.00'), findsOneWidget);
    expect(find.text('4.9'), findsOneWidget);
  });

  testWidgets('shows error view with Retry button and recovers on tap', (
    tester,
  ) async {
    var shouldFail = true;
    when(
      () => repository.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
        query: any(named: 'query'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer((_) async {
      if (shouldFail) throw const NetworkException('No internet connection.');
      return ProductPageResult(
        products: [sampleProduct(id: 1, title: 'Recovered Product')],
        total: 1,
        hasMore: false,
        isFromCache: false,
      );
    });

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Something went wrong'), findsOneWidget);
    expect(find.text('Retry'), findsOneWidget);

    shouldFail = false;
    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Recovered Product'), findsOneWidget);
  });

  testWidgets('shows offline banner and navigates to detail on tap', (
    tester,
  ) async {
    final product = sampleProduct(id: 1, title: 'Cached Watch');
    when(
      () => repository.getProducts(
        limit: any(named: 'limit'),
        skip: any(named: 'skip'),
        query: any(named: 'query'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async => ProductPageResult(
        products: [product],
        total: 1,
        hasMore: false,
        isFromCache: true,
      ),
    );
    when(() => repository.getProductById(1)).thenAnswer(
      (_) async => ProductDetailResult(product: product, isFromCache: true),
    );

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Offline mode: showing cached products'), findsOneWidget);
    await tester.tap(find.text('Cached Watch'));
    await tester.pumpAndSettle();
    expect(find.text('Specifications & Policies'), findsOneWidget);
  });
}

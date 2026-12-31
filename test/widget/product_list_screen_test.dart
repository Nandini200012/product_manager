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
  });

  testWidgets(
    'shows loading indicator then renders product image, title, price without category',
    (tester) async {
      final completer = Completer<ProductPageResult>();
      when(
        () => repository.getProducts(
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
              title: 'Fjallraven Backpack',
              price: 109.95,
              category: "men's clothing",
            ),
          ],
          isFromCache: false,
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Fjallraven Backpack'), findsOneWidget);
      expect(find.text('\$109.95'), findsOneWidget);
      expect(find.text("men's clothing"), findsNothing);
      expect(find.byType(SliverGrid), findsOneWidget);
    },
  );

  testWidgets('shows error view with Retry button and recovers on tap', (
    tester,
  ) async {
    var shouldFail = true;
    when(
      () => repository.getProducts(
        query: any(named: 'query'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer((_) async {
      if (shouldFail) throw const NetworkException('No internet connection.');
      return ProductPageResult(
        products: [sampleProduct(id: 1, title: 'Recovered Product')],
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
        query: any(named: 'query'),
        sort: any(named: 'sort'),
      ),
    ).thenAnswer(
      (_) async => ProductPageResult(products: [product], isFromCache: true),
    );
    when(() => repository.getProductById(1)).thenAnswer(
      (_) async => ProductDetailResult(product: product, isFromCache: true),
    );

    await tester.pumpWidget(_buildTestApp(repository));
    await tester.pumpAndSettle();

    expect(find.text('Offline mode: showing cached products'), findsOneWidget);
    await tester.tap(find.text('Cached Watch'));
    await tester.pumpAndSettle();
    expect(find.text('Description'), findsOneWidget);
  });
}

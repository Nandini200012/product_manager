import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/features/products/data/repositories/product_repository.dart';
import 'package:test_ecom/features/products/presentation/screens/product_detail_screen.dart';
import 'package:test_ecom/features/products/presentation/widgets/product_image_gallery.dart';

import '../fixtures/product_fixtures.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  testWidgets('renders title, price, description without category', (
    tester,
  ) async {
    final repository = MockProductRepository();
    final product = sampleProduct(
      id: 7,
      title: 'White Gold Plated Princess',
      price: 9.99,
      description: 'Classic Created Wedding Engagement Solitaire Diamond Ring.',
      category: 'jewelery',
    );

    when(() => repository.getProductById(7)).thenAnswer(
      (_) async => ProductDetailResult(product: product, isFromCache: false),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(product: product, repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('White Gold Plated Princess'), findsWidgets);
    expect(find.text('\$9.99'), findsOneWidget);
    expect(
      find.text('Classic Created Wedding Engagement Solitaire Diamond Ring.'),
      findsOneWidget,
    );
    expect(find.text('jewelery'), findsNothing);
    expect(find.text('Add to Cart'), findsOneWidget);
    expect(find.text('Buy Now'), findsOneWidget);
  });

  testWidgets('tapping gallery image opens full-screen carousel', (
    tester,
  ) async {
    final repository = MockProductRepository();
    final product = sampleProduct(
      id: 9,
      title: 'Gallery Product',
      image: 'https://fakestoreapi.com/img/1.png',
    );

    when(() => repository.getProductById(9)).thenAnswer(
      (_) async => ProductDetailResult(product: product, isFromCache: false),
    );

    await tester.pumpWidget(
      MaterialApp(
        home: ProductDetailScreen(product: product, repository: repository),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(PageView));
    await tester.pumpAndSettle();

    expect(find.byType(FullScreenImageCarousel), findsOneWidget);
    expect(find.text('1 / 1'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(FullScreenImageCarousel), findsNothing);
  });
}

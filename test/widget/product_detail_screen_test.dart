import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/features/products/data/models/product.dart';
import 'package:test_ecom/features/products/data/repositories/product_repository.dart';
import 'package:test_ecom/features/products/presentation/screens/product_detail_screen.dart';
import 'package:test_ecom/features/products/presentation/widgets/product_image_gallery.dart';

import '../fixtures/product_fixtures.dart';

class MockProductRepository extends Mock implements ProductRepository {}

void main() {
  testWidgets('renders all required product detail fields and reviews', (
    tester,
  ) async {
    final repository = MockProductRepository();
    final product = sampleProduct(
      id: 7,
      title: 'Luxury Face Serum',
      category: 'skin-care',
      price: 50.0,
      discountPercentage: 20.0,
      rating: 4.8,
      stock: 8,
      brand: 'GlowLab',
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

    expect(find.text('Luxury Face Serum'), findsWidgets);
    expect(find.text('Skin Care'), findsOneWidget);
    expect(find.text('by GlowLab'), findsOneWidget);
    expect(find.text('\$40.00'), findsOneWidget);
    expect(find.text('\$50.00'), findsOneWidget);
    expect(find.text('20.0% OFF'), findsOneWidget);
    expect(find.text('4.8'), findsWidgets);
    expect(find.text('Low Stock (8 left)'), findsOneWidget);
    expect(find.text('RCH45Q1A'), findsOneWidget);
    expect(find.text('1 month warranty'), findsOneWidget);
    expect(find.text('30 days return policy'), findsOneWidget);
    expect(find.text('Customer Reviews (1)'), findsOneWidget);
    expect(find.text('Scarlett Wright'), findsOneWidget);
    expect(find.text('Very satisfied!'), findsOneWidget);
    expect(find.text('Add to Cart'), findsOneWidget);
    expect(find.text('Buy Now'), findsOneWidget);
  });

  testWidgets('tapping gallery image opens full-screen carousel', (
    tester,
  ) async {
    final repository = MockProductRepository();
    final product = Product.fromJson({
      ...sampleProductJson(id: 9, title: 'Gallery Product'),
      'images': ['https://example.com/1.png', 'https://example.com/2.png'],
    });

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
    expect(find.text('1 / 2'), findsOneWidget);

    await tester.tap(find.byIcon(Icons.close_rounded));
    await tester.pumpAndSettle();

    expect(find.byType(FullScreenImageCarousel), findsNothing);
  });
}

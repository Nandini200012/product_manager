import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:mocktail/mocktail.dart';
import 'package:test_ecom/core/network/api_client.dart';
import 'package:test_ecom/features/products/data/datasources/product_remote_data_source.dart';

import '../fixtures/product_fixtures.dart';

class MockHttpClient extends Mock implements http.Client {}

void main() {
  late MockHttpClient httpClient;
  late ProductRemoteDataSourceImpl dataSource;

  setUpAll(() {
    registerFallbackValue(Uri.parse('https://fakestoreapi.com'));
  });

  setUp(() {
    httpClient = MockHttpClient();
    dataSource = ProductRemoteDataSourceImpl(
      apiClient: ApiClient(httpClient: httpClient),
    );
  });

  test('getProducts calls https://fakestoreapi.com/products', () async {
    when(() => httpClient.get(any())).thenAnswer(
      (_) async => http.Response(
        jsonEncode([
          sampleProductJson(id: 1, title: 'Mens Jacket', price: 55.99),
        ]),
        200,
      ),
    );

    final products = await dataSource.getProducts();
    final captured = verify(() => httpClient.get(captureAny())).captured;
    final uri = captured.single as Uri;

    expect(uri.toString(), 'https://fakestoreapi.com/products');
    expect(products, hasLength(1));
    expect(products.single.title, 'Mens Jacket');
    expect(products.single.price, 55.99);
  });

  test('getProductById calls https://fakestoreapi.com/products/{id}', () async {
    when(() => httpClient.get(any())).thenAnswer(
      (_) async => http.Response(
        jsonEncode(sampleProductJson(id: 7, title: 'White Gold Ring')),
        200,
      ),
    );

    final product = await dataSource.getProductById(7);
    final captured = verify(() => httpClient.get(captureAny())).captured;
    final uri = captured.single as Uri;

    expect(uri.toString(), 'https://fakestoreapi.com/products/7');
    expect(product.id, 7);
    expect(product.title, 'White Gold Ring');
  });
}

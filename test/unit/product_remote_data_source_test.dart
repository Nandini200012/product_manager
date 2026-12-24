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
    registerFallbackValue(Uri.parse('https://dummyjson.com'));
  });

  setUp(() {
    httpClient = MockHttpClient();
    dataSource = ProductRemoteDataSourceImpl(
      apiClient: ApiClient(httpClient: httpClient),
    );
  });

  test('getProducts with category calls /products/category/{slug}', () async {
    when(() => httpClient.get(any())).thenAnswer(
      (_) async => http.Response(
        jsonEncode({
          'products': [
            sampleProductJson(
              id: 122,
              title: 'iPhone 6',
              category: 'smartphones',
            ),
          ],
          'total': 16,
          'skip': 0,
          'limit': 16,
        }),
        200,
      ),
    );

    final response = await dataSource.getProducts(
      limit: 16,
      skip: 0,
      category: 'smartphones',
    );

    final captured = verify(() => httpClient.get(captureAny())).captured;
    final uri = captured.single as Uri;

    expect(uri.path, '/products/category/smartphones');
    expect(uri.queryParameters['limit'], '16');
    expect(uri.queryParameters['skip'], '0');
    expect(response.total, 16);
    expect(response.products.single.title, 'iPhone 6');
    expect(response.products.single.category, 'smartphones');
  });
}

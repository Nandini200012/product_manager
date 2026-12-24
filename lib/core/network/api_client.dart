import 'dart:async';
import 'dart:convert';
import 'dart:developer' as developer;
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

import '../error/exceptions.dart';

class ApiClient {
  ApiClient({
    http.Client? httpClient,
    this.timeout = const Duration(seconds: 15),
  }) : _httpClient = httpClient ?? http.Client();

  final http.Client _httpClient;
  final Duration timeout;

  Future<Map<String, dynamic>> getJson(Uri uri) async {
    final decoded = await _getDecoded(uri);
    if (decoded is! Map<String, dynamic>) {
      throw const ApiException('Unexpected response format from server.');
    }
    return decoded;
  }

  Future<List<dynamic>> getJsonList(Uri uri) async {
    final decoded = await _getDecoded(uri);
    if (decoded is! List<dynamic>) {
      throw const ApiException('Unexpected list response format from server.');
    }
    return decoded;
  }

  Future<dynamic> _getDecoded(Uri uri) async {
    try {
      if (kDebugMode) {
        developer.log('GET $uri', name: 'ApiClient');
      }
      final response = await _httpClient.get(uri).timeout(timeout);
      if (kDebugMode) {
        developer.log(
          'Response ${response.statusCode} ($uri): ${response.body}',
          name: 'ApiClient',
        );
      }

      if (response.statusCode < 200 || response.statusCode >= 300) {
        throw ApiException(
          'Request failed with status ${response.statusCode}.',
          statusCode: response.statusCode,
        );
      }

      return jsonDecode(response.body);
    } on SocketException catch (error) {
      _logError(uri, error);
      throw const NetworkException();
    } on TimeoutException catch (error) {
      _logError(uri, error);
      throw const NetworkException('Connection timed out. Please try again.');
    } on http.ClientException catch (error) {
      _logError(uri, error);
      throw const NetworkException('Unable to reach the server.');
    } on FormatException catch (error) {
      _logError(uri, error);
      throw const ApiException('Invalid JSON received from server.');
    }
  }

  void _logError(Uri uri, Object error) {
    if (kDebugMode) {
      developer.log('Error ($uri): $error', name: 'ApiClient', error: error);
    }
  }

  void dispose() {
    _httpClient.close();
  }
}

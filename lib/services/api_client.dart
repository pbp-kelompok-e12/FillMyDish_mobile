import 'dart:async';
import 'dart:convert';

import 'package:http/http.dart' as http;
import 'package:fillmydish_mobile/config.dart';

/// Exception thrown when an API request returns a non-2xx status code.
class ApiException implements Exception {
  const ApiException(this.statusCode, this.message);

  final int statusCode;
  final String message;

  @override
  String toString() => 'ApiException($statusCode): $message';
}

class NetworkException implements Exception {
  final String message;

  NetworkException(this.message);

  @override
  String toString() => message;
}

/// HTTP client for the MyPortfolio Django REST Framework backend.
class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  Uri _uri(String path) => Uri.parse('$baseUrl$path');

  Future<String> obtainToken(String username, String password) async {
    final response = await _request(
      () => _client.post(
        _uri('/api/auth/token/'),
        headers: {'Accept': 'application/json'},
        body: {'username': username, 'password': password},
      ),
    );
    return jsonDecode(response.body)['token'] as String;
  }

  Future<void> logout({required String token}) async {
    await post('/api/auth/logout/', token: token);
  }

  /// Sends an authenticated GET request and returns the successful response.
  Future<http.Response> get(String path, {required String token}) {
    return _request(
      () => _client.get(_uri(path), headers: _headers(token)),
    );
  }

  /// Sends an authenticated JSON POST request and returns the response.
  Future<http.Response> post(
    String path, {
    required String token,
    Object? body,
  }) {
    return _request(
      () => _client.post(
        _uri(path),
        headers: _headers(token, hasBody: body != null),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  /// Sends an authenticated JSON PUT request and returns the response.
  Future<http.Response> put(
    String path, {
    required String token,
    Object? body,
  }) {
    return _request(
      () => _client.put(
        _uri(path),
        headers: _headers(token, hasBody: body != null),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  /// Sends an authenticated JSON PATCH request and returns the response.
  Future<http.Response> patch(
    String path, {
    required String token,
    Object? body,
  }) {
    return _request(
      () => _client.patch(
        _uri(path),
        headers: _headers(token, hasBody: body != null),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  /// Sends an authenticated DELETE request and returns the response.
  Future<http.Response> delete(
    String path, {
    required String token,
    Object? body,
  }) {
    return _request(
      () => _client.delete(
        _uri(path),
        headers: _headers(token, hasBody: body != null),
        body: body == null ? null : jsonEncode(body),
      ),
    );
  }

  Map<String, String> _headers(String token, {bool hasBody = false}) => {
    'Accept': 'application/json',
    'Authorization': 'Token $token',
    if (hasBody) 'Content-Type': 'application/json',
  };

  Future<http.Response> _request(
    Future<http.Response> Function() send,
  ) async {
    try {
      final response = await send().timeout(const Duration(seconds: 15));
      _ensureSuccess(response);
      return response;
    } on TimeoutException {
      throw NetworkException('The request timed out');
    } on http.ClientException catch (e) {
      throw NetworkException('Connection failed: ${e.message}');
    }
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }
}

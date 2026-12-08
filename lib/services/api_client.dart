import 'dart:async';
import 'dart:convert';
import 'dart:io';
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
    try {
      final response = await _client.post(
        _uri('/api/auth/token/'),
        body: {'username': username, 'password': password},
      ).timeout(const Duration(seconds: 15));
      _ensureSuccess(response);
      return jsonDecode(response.body)['token'] as String;
    } on SocketException {
    // No internet, DNS failure, server unreachable
        throw NetworkException('No internet connection');
    } on TimeoutException {
        throw NetworkException('The request timed out');
    } on http.ClientException catch (e) {
      // Thrown by the http package (always on web, sometimes on mobile)
        throw NetworkException('Connection failed: ${e.message}');
    } on HandshakeException {
      // SSL/TLS problems
        throw NetworkException('Secure connection failed');
    }
  }

  Future<void> logout({required String token}) async {
    final response = await _client.post(
      _uri('/api/auth/logout/'),
      headers: {'Authorization': 'Token $token'},
    );
    _ensureSuccess(response);
  }

  Future<dynamic> requestJson(
    String method,
    String path, {
    required String token,
    Map<String, Object>? body,
  }) async {
    final request = http.Request(method, _uri(path));

    request.headers.addAll({
      'Authorization': 'Token $token',
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    });

    if (body != null) {
      request.body = jsonEncode(body);
    }

    final response = await http.Response.fromStream(
      await _client.send(request),
    );

    _ensureSuccess(response);

    if (response.body.isEmpty) {
      return null;
    }

    return jsonDecode(response.body);
  }
  
  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) {
      return;
    }
    throw ApiException(response.statusCode, response.body);
  }


}

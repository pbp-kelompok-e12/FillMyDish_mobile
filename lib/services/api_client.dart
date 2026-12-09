import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:fillmydish_mobile/models/login_result.dart';
import 'package:fillmydish_mobile/models/suspicious_log.dart';
import 'package:http/http.dart' as http;
import 'package:fillmydish_mobile/config.dart';
import 'package:fillmydish_mobile/models/recipe_summary.dart';
import 'package:fillmydish_mobile/models/recipe_detail.dart';
import 'package:fillmydish_mobile/screens/recipe_finder_page.dart';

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

  Future<LoginResult> obtainToken(String username, String password) {
    return _postForLoginResult('/api/auth/token/', {
      'username': username,
      'password': password,
    });
  }

  Future<LoginResult> register({
    required String username,
    required String email,
    required String fullName,
    required String password,
    required String passwordConfirmation,
  }) {
    return _postForLoginResult('/api/auth/register/', {
      'username': username,
      'email': email,
      'full_name': fullName,
      'password1': password,
      'password2': passwordConfirmation,
    });
  }

  Future<LoginResult> googleLogin(String idToken) {
    return _postForLoginResult('/api/auth/google/', {'id_token': idToken});
  }

  Future<LoginResult> _postForLoginResult(
    String path,
    Map<String, String> body,
  ) async {
    try {
      final response = await _client
          .post(_uri(path), body: body)
          .timeout(const Duration(seconds: 15));
      _ensureSuccess(response);
      return LoginResult.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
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

  Future<List<RecipeSummary>> searchRecipes(
    RecipeSearchQuery query, {
    required String token,
  }) async {
    final uri = Uri.parse('$baseUrl/api/recipes/')
        .replace(queryParameters: query.toQueryParameters());
    try {
      final response = await _client.get(
        uri,
        headers: {'Authorization': 'Token $token'},
      );
      _ensureSuccess(response);
      final data = jsonDecode(response.body) as Map<String, dynamic>;
      return (data['recipes'] as List)
          .map((e) => RecipeSummary.fromJson(e as Map<String, dynamic>))
          .toList();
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

  Future<RecipeDetail> fetchRecipeDetail(int id, {String? token}) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/api/recipes/$id/'),
        headers: {if (token != null) 'Authorization': 'Token $token'},
      );
      _ensureSuccess(response);
      return RecipeDetail.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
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

  Future<List<SuspiciousLog>> fetchLogs({required String token}) async {
    try {
      final response = await _client.get(
        Uri.parse('$baseUrl/api/logs/'),
        headers: {'Authorization': 'Token $token'},
      );
      _ensureSuccess(response);
      final data = jsonDecode(response.body) as List;
      return data
          .map((e) => SuspiciousLog.fromJson(e as Map<String, dynamic>))
          .toList();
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

  Future<SuspiciousLog> review(
    int id,
    LogStatus status, {
    required String token,
  }) async {
    assert(status != LogStatus.waiting, 'A review must clear or flag.');
    try {
      final response = await _client.post(
        Uri.parse('$baseUrl/api/logs/$id/review/'),
        headers: {
          'Authorization': 'Token $token',
          'Content-Type': 'application/json',
        },
        body: jsonEncode({'status': status.name}),
      );
      _ensureSuccess(response);
      return SuspiciousLog.fromJson(
        jsonDecode(response.body) as Map<String, dynamic>,
      );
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
}

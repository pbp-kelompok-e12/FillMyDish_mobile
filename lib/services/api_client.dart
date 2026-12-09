import 'dart:async';
import 'dart:convert';
import 'dart:io';
import 'package:fillmydish_mobile/config.dart';
import 'package:fillmydish_mobile/models/login_result.dart';
import 'package:fillmydish_mobile/models/profile_data.dart';
import 'package:fillmydish_mobile/models/recipe_detail.dart';
import 'package:fillmydish_mobile/models/recipe_summary.dart';
import 'package:fillmydish_mobile/models/suspicious_log.dart';
import 'package:fillmydish_mobile/screens/recipe_finder_page.dart';
import 'package:http/http.dart' as http;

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

/// HTTP client for the FillMyDish Django REST Framework backend.
class ApiClient {
  ApiClient({http.Client? client, this.baseUrl = apiBaseUrl})
    : _client = client ?? http.Client();

  final http.Client _client;
  final String baseUrl;

  void close() => _client.close();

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

  Future<ProfileData> fetchProfile({required String token}) async {
    final response = await get('/api/profile-page/', token: token);
    return ProfileData.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<ProfileData> updateProfile(
    ProfileData profile, {
    required String token,
  }) async {
    final request = http.MultipartRequest('PATCH', _uri('/api/profile-page/'))
      ..headers.addAll({
        'Accept': 'application/json',
        'Authorization': 'Token $token',
      })
      ..fields.addAll(profile.toMultipartFields());

    final imageBytes = profile.profileImageBytes;
    if (imageBytes != null) {
      request.files.add(
        http.MultipartFile.fromBytes(
          'profile_image',
          imageBytes,
          filename: 'profile.jpg',
        ),
      );
    }

    final response = await _request(
      () async => http.Response.fromStream(await _client.send(request)),
    );
    return ProfileData.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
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
    await post('/api/auth/logout/', token: token);
  }

  /// Sends a GET request and returns the successful response.
  Future<http.Response> get(String path, {String? token}) {
    return _request(() => _client.get(_uri(path), headers: _headers(token)));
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

  Map<String, String> _headers(String? token, {bool hasBody = false}) => {
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Token $token',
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
    } on http.ClientException catch (error) {
      throw NetworkException('Connection failed: ${error.message}');
    }
  }

  Future<dynamic> requestJson(
    String method,
    String path, {
    required String token,
    Map<String, Object>? body,
  }) async {
    late final http.Response response;
    switch (method.toUpperCase()) {
      case 'GET':
        response = await get(path, token: token);
        break;
      case 'POST':
        response = await post(path, token: token, body: body);
        break;
      case 'PUT':
        response = await put(path, token: token, body: body);
        break;
      case 'PATCH':
        response = await patch(path, token: token, body: body);
        break;
      case 'DELETE':
        response = await delete(path, token: token, body: body);
        break;
      default:
        throw ArgumentError.value(method, 'method', 'Unsupported HTTP method');
    }

    if (response.body.isEmpty) return null;
    return jsonDecode(response.body);
  }

  Future<List<RecipeSummary>> searchRecipes(
    RecipeSearchQuery query, {
    required String token,
  }) async {
    final uri = _uri('/api/recipes/')
        .replace(queryParameters: query.toQueryParameters());
    final response = await _request(
      () => _client.get(uri, headers: _headers(token)),
    );
    final data = jsonDecode(response.body) as Map<String, dynamic>;
    return (data['recipes'] as List<dynamic>)
        .map((item) => RecipeSummary.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<RecipeDetail> fetchRecipeDetail(int id, {String? token}) async {
    final response = await _request(
      () => _client.get(
        _uri('/api/recipes/$id/'),
        headers: {
          'Accept': 'application/json',
          if (token != null) 'Authorization': 'Token $token',
        },
      ),
    );
    return RecipeDetail.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  Future<List<SuspiciousLog>> fetchLogs({required String token}) async {
    final response = await get('/api/logs/', token: token);
    final data = jsonDecode(response.body) as List<dynamic>;
    return data
        .map((item) => SuspiciousLog.fromJson(item as Map<String, dynamic>))
        .toList();
  }

  Future<SuspiciousLog> review(
    int id,
    LogStatus status, {
    required String token,
  }) async {
    assert(status != LogStatus.waiting, 'A review must clear or flag.');
    final response = await post(
      '/api/logs/$id/review/',
      token: token,
      body: {'status': status.name},
    );
    return SuspiciousLog.fromJson(
      jsonDecode(response.body) as Map<String, dynamic>,
    );
  }

  void _ensureSuccess(http.Response response) {
    if (response.statusCode >= 200 && response.statusCode < 300) return;
    throw ApiException(response.statusCode, response.body);
  }
}

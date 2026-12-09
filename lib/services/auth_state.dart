import 'package:fillmydish_mobile/models/login_result.dart';
import 'package:flutter/foundation.dart';
import 'package:fillmydish_mobile/services/api_client.dart';

/// Holds the in-memory authentication token for the current session.
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken}) : _token = initialToken;

  final ApiClient _apiClient;
  String? _token;
  bool _isModerator = false;
  ApiClient get apiClient => _apiClient;

  String? get token => _token;
  bool get isModerator => _isModerator;
  bool get isLoggedIn => _token != null;

  Future<void> login(String username, String password) async {
    final result = await _apiClient.obtainToken(username, password);
    _acceptLoginResult(result);
  }

  Future<void> register({
    required String username,
    required String email,
    required String fullName,
    required String password,
    required String passwordConfirmation,
  }) async {
    final result = await _apiClient.register(
      username: username,
      email: email,
      fullName: fullName,
      password: password,
      passwordConfirmation: passwordConfirmation,
    );
    _acceptLoginResult(result);
  }

  Future<void> loginWithGoogleIdToken(String idToken) async {
    final result = await _apiClient.googleLogin(idToken);
    _acceptLoginResult(result);
  }

  void _acceptLoginResult(LoginResult result) {
    _token = result.token;
    _isModerator = result.isModerator;
    notifyListeners();
  }

  Future<void> logout() async {
    final current = _token;
    if (current == null) return;
    try {
      await _apiClient.logout(token: current);
    } on ApiException catch (e) {
      debugPrint('Server logout failed: $e');
    } catch (e) {
      debugPrint('Logout request failed (network?): $e');
    } finally {
      _token = null;
      _isModerator = false;
      notifyListeners();
    }
  }
}

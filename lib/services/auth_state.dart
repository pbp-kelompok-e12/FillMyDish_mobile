import 'package:flutter/foundation.dart';
import 'package:fillmydish_mobile/services/api_client.dart';

/// Holds the in-memory authentication token for the current session.
class AuthState extends ChangeNotifier {
  AuthState(this._apiClient, {String? initialToken}) : _token = initialToken;

 final ApiClient _apiClient;
  String? _token;

  ApiClient get apiClient => _apiClient;

  String? get token => _token;
  bool get isLoggedIn => _token != null;
  
  Future<void> login(String username, String password) async {
    _token = await _apiClient.obtainToken(username, password);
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
      notifyListeners();
    }
  }
}

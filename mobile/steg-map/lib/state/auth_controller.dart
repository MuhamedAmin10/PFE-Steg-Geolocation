import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../models/user_profile.dart';
import '../services/api_client.dart';

class AuthController extends ChangeNotifier {
  AuthController(this._apiClient);

  static const String _tokenKey = 'mobile_token';

  final ApiClient _apiClient;

  bool _initialized = false;
  bool _loading = false;
  String? _token;
  UserProfile? _user;
  String? _error;

  bool get initialized => _initialized;
  bool get loading => _loading;
  bool get isAuthenticated => _token != null && _token!.isNotEmpty && _user != null;
  UserProfile? get user => _user;
  String? get error => _error;
  ApiClient get apiClient => _apiClient;

  Future<void> initialize() async {
    if (_initialized) {
      return;
    }

    _loading = true;
    notifyListeners();

    final prefs = await SharedPreferences.getInstance();
    final savedToken = prefs.getString(_tokenKey);

    if (savedToken != null && savedToken.isNotEmpty) {
      _token = savedToken;
      _apiClient.setToken(savedToken);
      try {
        _user = await _apiClient.me();
      } catch (_) {
        await prefs.remove(_tokenKey);
        _token = null;
        _user = null;
      }
    }

    _initialized = true;
    _loading = false;
    notifyListeners();
  }

  Future<bool> login(String email, String password) async {
    _loading = true;
    _error = null;
    notifyListeners();

    try {
      final auth = await _apiClient.login(email: email, password: password);
      _token = auth.token;
      _user = auth.user;
      _apiClient.setToken(auth.token);

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString(_tokenKey, auth.token);

      _loading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString();
      _loading = false;
      notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    _loading = true;
    notifyListeners();

    try {
      await _apiClient.logout();
    } catch (_) {
      // Ignore logout network errors and clear local session anyway.
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_tokenKey);

    _token = null;
    _user = null;
    _error = null;
    _apiClient.setToken(null);

    _loading = false;
    notifyListeners();
  }
}

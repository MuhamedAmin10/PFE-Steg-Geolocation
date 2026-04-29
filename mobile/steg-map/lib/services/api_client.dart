import 'dart:convert';

import 'package:http/http.dart' as http;

import '../models/auth_payload.dart';
import '../models/mission.dart';
import '../models/mobile_notification.dart';
import '../models/user_profile.dart';

class ApiClient {
  ApiClient({http.Client? httpClient}) : _httpClient = httpClient ?? http.Client();

  static const String _defaultBaseUrl = 'http://10.0.2.2:8000/api/mobile';
  final http.Client _httpClient;
  String? _token;

  String get baseUrl => const String.fromEnvironment('API_BASE_URL', defaultValue: _defaultBaseUrl);

  void setToken(String? token) {
    _token = token;
  }

  Future<AuthPayload> login({
    required String email,
    required String password,
    String deviceName = 'flutter-tech-app',
  }) async {
    final response = await _httpClient.post(
      Uri.parse('$baseUrl/login'),
      headers: _jsonHeaders(),
      body: jsonEncode({
        'email': email,
        'password': password,
        'device_name': deviceName,
      }),
    );

    final body = _decode(response);
    _throwIfError(response, body);

    return AuthPayload.fromJson(body);
  }

  Future<UserProfile> me() async {
    final response = await _httpClient.get(
      Uri.parse('$baseUrl/me'),
      headers: _authHeaders(),
    );

    final body = _decode(response);
    _throwIfError(response, body);

    return UserProfile.fromJson((body['user'] ?? <String, dynamic>{}) as Map<String, dynamic>);
  }

  Future<List<Mission>> fetchActiveMissions() async {
    final response = await _httpClient.get(
      Uri.parse('$baseUrl/missions/active'),
      headers: _authHeaders(),
    );

    final body = _decode(response);
    _throwIfError(response, body);

    final list = (body['missions'] ?? <dynamic>[]) as List<dynamic>;
    return list.map((item) => Mission.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<List<Mission>> fetchCompletedMissions() async {
    final response = await _httpClient.get(
      Uri.parse('$baseUrl/missions/completed'),
      headers: _authHeaders(),
    );

    final body = _decode(response);
    _throwIfError(response, body);

    final list = (body['missions'] ?? <dynamic>[]) as List<dynamic>;
    return list.map((item) => Mission.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<Mission> fetchMissionDetail(int missionId) async {
    final response = await _httpClient.get(
      Uri.parse('$baseUrl/missions/$missionId'),
      headers: _authHeaders(),
    );

    final body = _decode(response);
    _throwIfError(response, body);

    return Mission.fromJson((body['mission'] ?? <String, dynamic>{}) as Map<String, dynamic>);
  }

  Future<List<MobileNotification>> fetchNotifications({DateTime? since}) async {
    final query = <String, String>{};
    if (since != null) {
      query['since'] = since.toIso8601String();
    }

    final uri = Uri.parse('$baseUrl/notifications').replace(queryParameters: query.isEmpty ? null : query);

    final response = await _httpClient.get(uri, headers: _authHeaders());

    final body = _decode(response);
    _throwIfError(response, body);

    final list = (body['notifications'] ?? <dynamic>[]) as List<dynamic>;
    return list.map((item) => MobileNotification.fromJson(item as Map<String, dynamic>)).toList();
  }

  Future<void> sendTimeLog(int missionId, String action) async {
    final response = await _httpClient.post(
      Uri.parse('$baseUrl/missions/$missionId/time-log'),
      headers: _authHeaders(),
      body: jsonEncode({'action': action}),
    );

    final body = _decode(response);
    _throwIfError(response, body);
  }

  Future<void> logout() async {
    final response = await _httpClient.post(
      Uri.parse('$baseUrl/logout'),
      headers: _authHeaders(),
    );

    if (response.body.isNotEmpty) {
      final body = _decode(response);
      _throwIfError(response, body);
      return;
    }

    if (response.statusCode >= 400) {
      throw ApiException('Logout failed with status ${response.statusCode}.');
    }
  }

  Map<String, String> _jsonHeaders() {
    return <String, String>{
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }

  Map<String, String> _authHeaders() {
    return <String, String>{
      ..._jsonHeaders(),
      if (_token != null && _token!.isNotEmpty) 'Authorization': 'Bearer $_token',
    };
  }

  Map<String, dynamic> _decode(http.Response response) {
    if (response.body.isEmpty) {
      return <String, dynamic>{};
    }

    final decoded = jsonDecode(response.body);
    if (decoded is Map<String, dynamic>) {
      return decoded;
    }

    return <String, dynamic>{'data': decoded};
  }

  void _throwIfError(http.Response response, Map<String, dynamic> body) {
    if (response.statusCode < 400) {
      return;
    }

    final message = (body['message'] ?? 'Request failed with status ${response.statusCode}.').toString();
    throw ApiException(message);
  }
}

class ApiException implements Exception {
  ApiException(this.message);

  final String message;

  @override
  String toString() => message;
}

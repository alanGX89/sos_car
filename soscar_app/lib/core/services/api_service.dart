import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';

class ApiService {
  // ⚠️ Cambia esta URL al IP de tu servidor o dominio en producción
  static const String _baseUrl = 'http://10.0.2.2:3001/api';

  // ── Token ──────────────────────────────────────────────────────────────────
  Future<String?> getToken() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString('auth_token');
  }

  Future<Map<String, String>> _authHeaders() async {
    final token = await getToken();
    return {
      'Content-Type': 'application/json',
      if (token != null) 'Authorization': 'Bearer $token',
    };
  }

  // ── Helpers ────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> get(String path) async {
    final headers = await _authHeaders();
    final response = await http.get(Uri.parse('$_baseUrl$path'), headers: headers);
    return _parse(response);
  }

  Future<Map<String, dynamic>> post(String path, Map<String, dynamic> body) async {
    final headers = await _authHeaders();
    final response = await http.post(
      Uri.parse('$_baseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _parse(response);
  }

  Future<Map<String, dynamic>> put(String path, Map<String, dynamic> body) async {
    final headers = await _authHeaders();
    final response = await http.put(
      Uri.parse('$_baseUrl$path'),
      headers: headers,
      body: jsonEncode(body),
    );
    return _parse(response);
  }

  Map<String, dynamic> _parse(http.Response r) {
    final data = jsonDecode(r.body);
    if (r.statusCode >= 400) {
      throw ApiException(data['error'] ?? 'Error del servidor', r.statusCode);
    }
    return data is Map<String, dynamic> ? data : {'data': data};
  }

  // ── Auth ───────────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> loginClient(String email, String password) =>
      post('/auth/client/login', {'email': email, 'password': password});

  Future<Map<String, dynamic>> loginMechanic(String email, String password) =>
      post('/auth/mechanic/login', {'email': email, 'password': password});

  Future<Map<String, dynamic>> loginAdmin(String email, String password) =>
      post('/auth/admin/login', {'email': email, 'password': password});

  // ── Tracking ───────────────────────────────────────────────────────────────
  Future<void> sendLocation(double lat, double lng) async {
    try {
      await put('/tracking/location', {'latitude': lat, 'longitude': lng});
    } catch (_) {
      // silencioso — la UI no debe romperse si falla un ping de ubicación
    }
  }

  Future<Map<String, dynamic>> getMechanicLocation(String mechanicId) =>
      get('/tracking/mechanic/$mechanicId');

  // ── Solicitudes ────────────────────────────────────────────────────────────
  Future<Map<String, dynamic>> createRequest(Map<String, dynamic> data) =>
      post('/requests', data);

  Future<dynamic> getMyRequests() async {
    final headers = await _authHeaders();
    final r = await http.get(Uri.parse('$_baseUrl/requests/my'), headers: headers);
    if (r.statusCode >= 400) throw ApiException('Error al obtener solicitudes', r.statusCode);
    return jsonDecode(r.body);
  }

  Future<Map<String, dynamic>> acceptRequest(String requestId) =>
      put('/requests/$requestId/accept', {});

  Future<Map<String, dynamic>> updateRequestStatus(String requestId, String action) =>
      put('/requests/$requestId/$action', {});

  // ── Mecánicos ──────────────────────────────────────────────────────────────
  Future<dynamic> getMechanics({String? city, String? specialty}) async {
    final headers = await _authHeaders();
    final params = <String, String>{};
    if (city != null) params['city'] = city;
    if (specialty != null) params['specialty'] = specialty;
    final uri = Uri.parse('$_baseUrl/mechanics').replace(queryParameters: params);
    final r = await http.get(uri, headers: headers);
    if (r.statusCode >= 400) throw ApiException('Error al obtener mecánicos', r.statusCode);
    return jsonDecode(r.body);
  }

  Future<Map<String, dynamic>> getMechanic(String id) => get('/mechanics/$id');

  Future<Map<String, dynamic>> updateAvailability(bool isAvailable) =>
      put('/mechanics/me/availability', {'is_available': isAvailable});
}

class ApiException implements Exception {
  final String message;
  final int statusCode;
  const ApiException(this.message, this.statusCode);

  @override
  String toString() => 'ApiException($statusCode): $message';
}

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/services/api_service.dart';

enum AuthRole { none, client, mechanic }

class AuthUser {
  final String id;
  final String fullName;
  final String email;
  final String? city;
  const AuthUser({required this.id, required this.fullName, required this.email, this.city});

  String get firstName => fullName.split(' ').first;
}

class AuthMechanic {
  final String id;
  final String fullName;
  final String email;
  final String? city;
  final String verificationStatus;
  final bool isVerified;
  final String? profileImageUrl;
  final double rating;
  final int jobsCompleted;
  const AuthMechanic({
    required this.id,
    required this.fullName,
    required this.email,
    this.city,
    required this.verificationStatus,
    required this.isVerified,
    this.profileImageUrl,
    required this.rating,
    required this.jobsCompleted,
  });

  String get firstName => fullName.split(' ').first;
}

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  AuthRole _role = AuthRole.none;
  AuthUser? _user;
  AuthMechanic? _mechanic;
  bool _isLoading = false;
  String? _error;

  AuthRole get role => _role;
  AuthUser? get currentUser => _user;
  AuthMechanic? get currentMechanic => _mechanic;
  bool get isLoading => _isLoading;
  String? get error => _error;
  bool get isAuthenticated => _role != AuthRole.none;

  AuthProvider() {
    _restoreSession();
  }

  Future<void> _restoreSession() async {
    final prefs = await SharedPreferences.getInstance();
    final token = prefs.getString('auth_token');
    final roleStr = prefs.getString('auth_role');
    if (token == null || roleStr == null) return;

    _role = roleStr == 'client' ? AuthRole.client
          : roleStr == 'mechanic' ? AuthRole.mechanic
          : AuthRole.none;

    if (_role == AuthRole.client) {
      final id       = prefs.getString('user_id') ?? '';
      final fullName = prefs.getString('user_name') ?? '';
      final email    = prefs.getString('user_email') ?? '';
      final city     = prefs.getString('user_city');
      _user = AuthUser(id: id, fullName: fullName, email: email, city: city);
    } else if (_role == AuthRole.mechanic) {
      final id       = prefs.getString('user_id') ?? '';
      final fullName = prefs.getString('user_name') ?? '';
      final email    = prefs.getString('user_email') ?? '';
      final city     = prefs.getString('user_city');
      final vStatus  = prefs.getString('verification_status') ?? 'pending';
      _mechanic = AuthMechanic(
        id: id, fullName: fullName, email: email, city: city,
        verificationStatus: vStatus, isVerified: vStatus == 'approved',
        profileImageUrl: prefs.getString('profile_image'),
        rating: prefs.getDouble('rating') ?? 0.0,
        jobsCompleted: prefs.getInt('jobs_completed') ?? 0,
      );
    }
    notifyListeners();
  }

  Future<bool> loginClient(String email, String password) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final data = await _api.loginClient(email, password);
      final token = data['token'] as String;
      final user  = data['user']  as Map<String, dynamic>;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token',  token);
      await prefs.setString('auth_role',   'client');
      await prefs.setString('user_id',     user['id']);
      await prefs.setString('user_name',   user['full_name']);
      await prefs.setString('user_email',  user['email']);
      if (user['city'] != null) await prefs.setString('user_city', user['city']);

      _user = AuthUser(
        id: user['id'], fullName: user['full_name'],
        email: user['email'], city: user['city'],
      );
      _role = AuthRole.client;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('ApiException(401): ', '');
      _isLoading = false; notifyListeners();
      return false;
    }
  }

  Future<bool> loginMechanic(String email, String password) async {
    _isLoading = true; _error = null; notifyListeners();
    try {
      final data     = await _api.loginMechanic(email, password);
      final token    = data['token'] as String;
      final mechanic = data['mechanic'] as Map<String, dynamic>;

      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('auth_token',          token);
      await prefs.setString('auth_role',           'mechanic');
      await prefs.setString('user_id',             mechanic['id']);
      await prefs.setString('user_name',           mechanic['full_name']);
      await prefs.setString('user_email',          mechanic['email']);
      await prefs.setString('verification_status', mechanic['verification_status'] ?? 'pending');
      if (mechanic['profile_image_url'] != null)
        await prefs.setString('profile_image', mechanic['profile_image_url']);
      await prefs.setDouble('rating',        (mechanic['rating'] ?? 0.0).toDouble());
      await prefs.setInt('jobs_completed',   mechanic['jobs_completed'] ?? 0);

      _mechanic = AuthMechanic(
        id: mechanic['id'], fullName: mechanic['full_name'],
        email: mechanic['email'],
        verificationStatus: mechanic['verification_status'] ?? 'pending',
        isVerified: mechanic['is_verified'] ?? false,
        profileImageUrl: mechanic['profile_image_url'],
        rating: (mechanic['rating'] ?? 0.0).toDouble(),
        jobsCompleted: mechanic['jobs_completed'] ?? 0,
      );
      _role = AuthRole.mechanic;
      _isLoading = false;
      notifyListeners();
      return true;
    } catch (e) {
      _error = e.toString().replaceAll('ApiException(401): ', '');
      _isLoading = false; notifyListeners();
      return false;
    }
  }

  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.clear();
    _role = AuthRole.none;
    _user = null;
    _mechanic = null;
    notifyListeners();
  }

  void clearError() { _error = null; notifyListeners(); }
}

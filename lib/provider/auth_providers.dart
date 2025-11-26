// lib/provider/auth_provider.dart
import 'package:flutter/material.dart';
import '../services/api_service.dart';

class AuthProvider extends ChangeNotifier {
  final ApiService _api = ApiService();

  bool isLoading = false;
  bool isAuthenticated = false;
  Map<String, dynamic>? user;
  String? errorMessage;

  // 🔹 Login
  Future<bool> login(String username, String password) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final resp = await _api.login(username: username, password: password);

      if (resp != null && resp['user'] != null) {
        user = Map<String, dynamic>.from(resp['user']);
        isAuthenticated = true;
        isLoading = false;
        notifyListeners();
        return true;
      } else {
        errorMessage = resp != null
            ? (resp['message'] ?? 'Login failed')
            : 'Invalid response from server';
      }
    } catch (e) {
      errorMessage = 'Connection error: $e';
    }

    isLoading = false;
    notifyListeners();
    return false;
  }

  // 🔹 Register
  Future<bool> register({
    required String fullname,
    required String username,
    required String email,
    required String password,
    required String phone,
  }) async {
    isLoading = true;
    errorMessage = null;
    notifyListeners();

    try {
      final resp = await _api.register(
        fullname: fullname,
        username: username,
        email: email,
        password: password,
        phone: phone,
      );

      if (resp != null && resp['message'] != null) {
        isLoading = false;
        notifyListeners();
        return true;
      } else {
        errorMessage = resp != null
            ? (resp['message'] ?? 'Registration failed')
            : 'Invalid response from server';
      }
    } catch (e) {
      errorMessage = 'Connection error: $e';
    }

    isLoading = false;
    notifyListeners();
    return false;
  }

  // 🔹 Logout
  void logout() {
    user = null;
    isAuthenticated = false;
    notifyListeners();
  }
}

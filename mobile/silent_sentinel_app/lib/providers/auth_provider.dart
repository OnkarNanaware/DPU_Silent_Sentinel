import 'package:flutter/material.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  String? _userId;
  String? _userEmail;

  bool get isAuthenticated => _isAuthenticated;
  String? get userId => _userId;
  String? get userEmail => _userEmail;

  Future<bool> login(String email, String password) async {
    try {
      // TODO: Implement Firebase Authentication
      // For now, simple mock authentication
      await Future.delayed(const Duration(seconds: 1));
      
      _isAuthenticated = true;
      _userId = 'user_123';
      _userEmail = email;
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Login error: $e');
      return false;
    }
  }

  Future<bool> register(String email, String password, String name) async {
    try {
      // TODO: Implement Firebase Authentication
      await Future.delayed(const Duration(seconds: 1));
      
      _isAuthenticated = true;
      _userId = 'user_123';
      _userEmail = email;
      
      notifyListeners();
      return true;
    } catch (e) {
      debugPrint('Registration error: $e');
      return false;
    }
  }

  Future<void> logout() async {
    _isAuthenticated = false;
    _userId = null;
    _userEmail = null;
    notifyListeners();
  }

  Future<void> checkAuthStatus() async {
    // TODO: Check Firebase auth state
    await Future.delayed(const Duration(milliseconds: 500));
    // For now, assume not authenticated
    _isAuthenticated = false;
    notifyListeners();
  }
}

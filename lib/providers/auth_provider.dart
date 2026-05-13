import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../utils/constants.dart';

class AuthProvider extends ChangeNotifier {
  UserModel? _currentUser;
  bool _isLoading = false;
  String? _errorMessage;

  // In-memory registered users (for Sign Up mock)
  final Map<String, String> _registeredUsers = {
    MockCredentials.email: MockCredentials.password,
  };
  final Map<String, String> _registeredNames = {
    MockCredentials.email: MockCredentials.displayName,
  };

  UserModel? get currentUser => _currentUser;
  bool get isAuthenticated => _currentUser != null;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  /// Attempt login with email and password.
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    // Simulate network delay
    await Future.delayed(const Duration(milliseconds: 800));

    final trimmedEmail = email.trim().toLowerCase();
    final storedPassword = _registeredUsers[trimmedEmail];

    if (storedPassword != null && storedPassword == password) {
      _currentUser = UserModel(
        email: trimmedEmail,
        displayName: _registeredNames[trimmedEmail] ?? 'User',
      );
      _isLoading = false;
      _errorMessage = null;
      notifyListeners();
      return true;
    } else {
      _isLoading = false;
      _errorMessage = AppStrings.loginFailed;
      notifyListeners();
      return false;
    }
  }

  /// Register a new user (mock - stored in memory).
  Future<bool> signUp(String name, String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.delayed(const Duration(milliseconds: 800));

    final trimmedEmail = email.trim().toLowerCase();

    if (_registeredUsers.containsKey(trimmedEmail)) {
      _isLoading = false;
      _errorMessage = 'Email sudah terdaftar.';
      notifyListeners();
      return false;
    }

    _registeredUsers[trimmedEmail] = password;
    _registeredNames[trimmedEmail] = name.trim();

    _isLoading = false;
    _errorMessage = null;
    notifyListeners();
    return true;
  }

  /// Clear session and log out.
  void logout() {
    _currentUser = null;
    _errorMessage = null;
    notifyListeners();
  }

  /// Clear any displayed error.
  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}

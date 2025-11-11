import 'package:flutter/foundation.dart';

import '../services/auth_service.dart';

class AuthProvider extends ChangeNotifier {
  final AuthService _authService;
  UserData? _userData;

  UserData? get userData => _userData;

  bool _isLoggedIn = false;
  bool get isLoggedIn => _isLoggedIn;

  AuthProvider(this._authService) {
    _initialize();
  }

  Future<void> _initialize() async {
    _isLoggedIn = await _authService.isLoggedIn();
    _userData = await _authService.loadUserData();

    notifyListeners();
  }

  Future<bool> signInWithEmail({
    required String email,
    required String password,
  }) async {
    final success = await _authService.loginWithEmail(
      email: email,
      password: password,
    );
    _isLoggedIn = success;
    _userData = await _authService.loadUserData();

    notifyListeners();
    return success;
  }

  Future<bool> signInWithGoogle() async {
    final success = await _authService.signInWithGoogle();
    _isLoggedIn = success;
    _userData = await _authService.loadUserData();

    notifyListeners();
    return success;
  }

  Future<void> logout() async {
    await _authService.logout();
    _isLoggedIn = false;
    notifyListeners();
  }

  Future<void> register({
    required String email,
    required String password,
    required String name,
  }) async {
    final success = await _authService.register(
      email: email,
      password: password,
      name: name,
    );
    _isLoggedIn = success;
    _userData = await _authService.loadUserData();

    notifyListeners();
  }

  /// Load JWT directly if needed by network layer
  Future<String?> getJwt() => _authService.loadJwt();
}

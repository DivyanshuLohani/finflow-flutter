import 'dart:convert';

import 'package:fin_flow/utils/consts.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

class AuthService {
  static const _storage = FlutterSecureStorage();
  static const _jwtKey = 'auth_token';

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  /// Returns true if a JWT is stored locally
  Future<bool> isLoggedIn() async {
    final token = await _storage.read(key: _jwtKey);
    return token != null && token.isNotEmpty;
  }

  /// Retrieves the stored JWT or null
  Future<String?> loadJwt() async {
    return await _storage.read(key: _jwtKey);
  }

  /// Clear credentials and logout user
  Future<void> logout() async {
    await _googleSignIn.signOut();
    await _storage.delete(key: _jwtKey);
  }

  Future<bool> loginWithEmail({
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("${APIUrls.baseUrl}/mobile/login"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final jwt = data['token'];
        if (jwt == null) {
          throw Exception("JWT not found in response");
        }

        await _storage.write(key: _jwtKey, value: jwt);
        return true;
      }
    } catch (e) {
      print(e);
      return false;
    }
    return false;
  }

  /// Sign in with Google → Exchange ID token with backend → Store JWT
  Future<bool> signInWithGoogle() async {
    try {
      final googleUser = await _googleSignIn.authenticate(
        scopeHint: ['email', 'profile'],
      );

      final googleAuth = googleUser.authentication;
      final idToken = googleAuth.idToken;
      if (idToken == null) throw Exception("Missing Google ID Token");

      final response = await http.post(
        Uri.parse("https://your-backend.com/api/mobile/google-login"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'idToken': idToken}),
      );

      if (response.statusCode != 200) {
        throw Exception("Login failed: ${response.body}");
      }

      final data = jsonDecode(response.body);
      final jwt = data['token'];

      if (jwt == null) {
        throw Exception("JWT not found in response");
      }

      await _storage.write(key: _jwtKey, value: jwt);
      return true;
    } catch (e) {
      print("Auth error: $e");
      return false;
    }
  }
}

import 'dart:convert';

import 'package:fin_flow/utils/consts.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:http/http.dart' as http;

// User Data as class with only name, email, image
class UserData {
  final String name;
  final String email;
  final String? image;

  UserData({required this.name, required this.email, required this.image});

  factory UserData.fromJson(Map<String, dynamic> json) {
    return UserData(
      name: json['name'],
      email: json['email'],
      image: json['image'],
    );
  }
  Map<String, dynamic> toJson() {
    return {'name': name, 'email': email, 'image': image};
  }
}

class AuthService {
  static const _storage = FlutterSecureStorage();

  static const _jwtKey = 'auth_token';
  static const _pinKey = "user_pin";
  static const _userKey = "user_data";

  final GoogleSignIn _googleSignIn = GoogleSignIn.instance;

  Future<void> saveUserData(UserData data) async {
    await _storage.write(key: _userKey, value: jsonEncode(data.toJson()));
  }

  Future<UserData?> loadUserData() async {
    final data = await _storage.read(key: _userKey);
    if (data == null) {
      return null;
    }
    try {
      return UserData.fromJson(jsonDecode(data));
    } catch (e) {
      return null;
    }
  }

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
    await _storage.delete(key: _pinKey);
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
        await saveUserData(UserData.fromJson(data['user']));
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
        Uri.parse("${APIUrls.baseUrl}/mobile/login/google"),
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
      await saveUserData(UserData.fromJson(data['user']));
      return true;
    } catch (e) {
      print("Auth error: $e");
      return false;
    }
  }

  Future<bool> register({
    required String name,
    required String email,
    required String password,
  }) async {
    try {
      final response = await http.post(
        Uri.parse("${APIUrls.baseUrl}/mobile/register"),
        headers: {'Content-Type': 'application/json'},
        body: jsonEncode({'email': email, 'password': password, 'name': name}),
      );
      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        final jwt = data['token'];
        if (jwt == null) {
          throw Exception("JWT not found in response");
        }
        await _storage.write(key: _jwtKey, value: jwt);
        await saveUserData(UserData.fromJson(data['user']));
        return true;
      }
    } catch (e) {
      print(e);
      return false;
    }
    return false;
  }
}

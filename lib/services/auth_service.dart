import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'profile_service.dart';

class AuthUser {
  final String name;
  final String username;
  final String email;
  final String password;

  AuthUser({
    required this.name,
    required this.username,
    required this.email,
    required this.password,
  });

  factory AuthUser.fromJson(Map<String, dynamic> json) {
    return AuthUser(
      name: json['name']?.toString() ?? '',
      username: json['username']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      password: json['password']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'username': username,
      'email': email,
      'password': password,
    };
  }
}

class AuthService {
  static const String _usersKey = 'cinecatalog_registered_users';
  static const String _sessionKey = 'cinecatalog_current_user';

  static final ValueNotifier<bool> isLoggedInNotifier =
      ValueNotifier<bool>(false);
  static AuthUser? _currentUser;

  static AuthUser? get currentUser => _currentUser;

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? sessionRaw = prefs.getString(_sessionKey);
    if (sessionRaw != null && sessionRaw.isNotEmpty) {
      _currentUser =
          AuthUser.fromJson(json.decode(sessionRaw) as Map<String, dynamic>);
      isLoggedInNotifier.value = true;
    } else {
      _currentUser = null;
      isLoggedInNotifier.value = false;
    }
  }

  static Future<List<AuthUser>> _getRegisteredUsers() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> rawList = prefs.getStringList(_usersKey) ?? [];
    return rawList
        .map((item) =>
            AuthUser.fromJson(json.decode(item) as Map<String, dynamic>))
        .toList();
  }

  static Future<String?> register({
    required String name,
    required String username,
    required String email,
    required String password,
  }) async {
    final users = await _getRegisteredUsers();
    final normalizedEmail = email.trim().toLowerCase();
    final normalizedUsername = username.trim().toLowerCase();

    final exists = users.any(
      (u) =>
          u.email.toLowerCase() == normalizedEmail ||
          u.username.toLowerCase() == normalizedUsername,
    );

    if (exists) {
      return 'Email atau username sudah terdaftar. Silakan gunakan yang lain.';
    }

    final newUser = AuthUser(
      name: name.trim(),
      username: normalizedUsername,
      email: normalizedEmail,
      password: password,
    );

    users.add(newUser);
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(
      _usersKey,
      users.map((u) => json.encode(u.toJson())).toList(),
    );

    await _setSession(newUser);
    return null;
  }

  static Future<String?> login({
    required String identifier,
    required String password,
  }) async {
    final users = await _getRegisteredUsers();
    final query = identifier.trim().toLowerCase();

    final matching = users.where(
      (u) =>
          (u.email.toLowerCase() == query ||
              u.username.toLowerCase() == query) &&
          u.password == password,
    );

    if (matching.isEmpty) {
      return 'Email/username atau kata sandi salah.';
    }

    await _setSession(matching.first);
    return null;
  }

  static Future<void> _setSession(AuthUser user) async {
    _currentUser = user;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_sessionKey, json.encode(user.toJson()));

    final displayHandle =
        user.username.startsWith('@') ? user.username : '@${user.username}';
    final currentProfile = ProfileService.profileNotifier.value;
    await ProfileService.updateProfile(
      UserProfile(
        name: user.name,
        username: displayHandle,
        bio: currentProfile.bio,
        favoriteGenre: currentProfile.favoriteGenre,
      ),
    );

    isLoggedInNotifier.value = true;
  }

  static Future<void> logout() async {
    _currentUser = null;
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_sessionKey);
    isLoggedInNotifier.value = false;
  }
}

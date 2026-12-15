import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class UserProfile {
  final String name;
  final String username;
  final String bio;
  final String favoriteGenre;

  const UserProfile({
    required this.name,
    required this.username,
    required this.bio,
    required this.favoriteGenre,
  });

  factory UserProfile.defaultProfile() {
    return const UserProfile(
      name: 'Ahmad Cinephile',
      username: '@ahmad_movies',
      bio: 'Penikmat film & pengulas cerita layar lebar.',
      favoriteGenre: 'Drama & Fantasy',
    );
  }

  factory UserProfile.fromJson(Map<String, dynamic> json) {
    return UserProfile(
      name: json['name']?.toString() ?? 'Ahmad Cinephile',
      username: json['username']?.toString() ?? '@ahmad_movies',
      bio: json['bio']?.toString() ??
          'Penikmat film & pengulas cerita layar lebar.',
      favoriteGenre: json['favoriteGenre']?.toString() ?? 'Drama & Fantasy',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'name': name,
      'username': username,
      'bio': bio,
      'favoriteGenre': favoriteGenre,
    };
  }
}

class ProfileService {
  static const String _storageKey = 'cinecatalog_user_profile';
  static final ValueNotifier<UserProfile> profileNotifier =
      ValueNotifier<UserProfile>(UserProfile.defaultProfile());

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final String? raw = prefs.getString(_storageKey);
    if (raw != null && raw.isNotEmpty) {
      profileNotifier.value =
          UserProfile.fromJson(json.decode(raw) as Map<String, dynamic>);
    }
  }

  static Future<void> updateProfile(UserProfile profile) async {
    profileNotifier.value = profile;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_storageKey, json.encode(profile.toJson()));
  }
}

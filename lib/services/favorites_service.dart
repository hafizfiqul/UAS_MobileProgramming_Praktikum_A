import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie_model.dart';

class FavoritesService {
  static const String _storageKey = 'cinecatalog_favorites';
  static final ValueNotifier<List<Movie>> favoritesNotifier =
      ValueNotifier<List<Movie>>([]);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> rawList = prefs.getStringList(_storageKey) ?? [];
    favoritesNotifier.value = rawList
        .map((item) => Movie.fromJson(json.decode(item) as Map<String, dynamic>))
        .toList();
  }

  static bool isFavorite(String movieId) {
    return favoritesNotifier.value.any((m) => m.id == movieId);
  }

  static Future<bool> toggleFavorite(Movie movie) async {
    final currentList = List<Movie>.from(favoritesNotifier.value);
    final index = currentList.indexWhere((m) => m.id == movie.id);
    bool added;

    if (index >= 0) {
      currentList.removeAt(index);
      added = false;
    } else {
      currentList.insert(0, movie);
      added = true;
    }

    favoritesNotifier.value = currentList;
    await _persist(currentList);
    return added;
  }

  static Future<void> clearFavorites() async {
    favoritesNotifier.value = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  static Future<void> _persist(List<Movie> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = list.map((m) => json.encode(m.toJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
  }
}

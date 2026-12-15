import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie_model.dart';

class WatchlistService {
  static const String _storageKey = 'cinecatalog_watchlist';
  static final ValueNotifier<List<Movie>> watchlistNotifier =
      ValueNotifier<List<Movie>>([]);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> rawList = prefs.getStringList(_storageKey) ?? [];
    watchlistNotifier.value = rawList
        .map((item) => Movie.fromJson(json.decode(item)))
        .toList();
  }

  static bool isSaved(String movieId) {
    return watchlistNotifier.value.any((m) => m.id == movieId);
  }

  static Future<bool> toggleWatchlist(Movie movie) async {
    final currentList = List<Movie>.from(watchlistNotifier.value);
    final index = currentList.indexWhere((m) => m.id == movie.id);
    bool added;

    if (index >= 0) {
      currentList.removeAt(index);
      added = false;
    } else {
      currentList.add(movie);
      added = true;
    }

    watchlistNotifier.value = currentList;
    final prefs = await SharedPreferences.getInstance();
    final encoded = currentList.map((m) => json.encode(m.toJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
    return added;
  }
}
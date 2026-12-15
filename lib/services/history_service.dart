import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/movie_model.dart';

class WatchedMovieItem {
  final Movie movie;
  final DateTime watchedAt;

  WatchedMovieItem({
    required this.movie,
    required this.watchedAt,
  });

  factory WatchedMovieItem.fromJson(Map<String, dynamic> json) {
    return WatchedMovieItem(
      movie: Movie.fromJson(json['movie'] as Map<String, dynamic>),
      watchedAt: DateTime.tryParse(json['watchedAt']?.toString() ?? '') ??
          DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'movie': movie.toJson(),
      'watchedAt': watchedAt.toIso8601String(),
    };
  }

  String get formattedDate {
    final d = watchedAt;
    final day = d.day.toString().padLeft(2, '0');
    final month = d.month.toString().padLeft(2, '0');
    final hour = d.hour.toString().padLeft(2, '0');
    final minute = d.minute.toString().padLeft(2, '0');
    return '$day/$month/${d.year} • $hour:$minute WIB';
  }
}

class HistoryService {
  static const String _storageKey = 'cinecatalog_watch_history';
  static final ValueNotifier<List<WatchedMovieItem>> historyNotifier =
      ValueNotifier<List<WatchedMovieItem>>([]);

  static Future<void> init() async {
    final prefs = await SharedPreferences.getInstance();
    final List<String> rawList = prefs.getStringList(_storageKey) ?? [];
    historyNotifier.value = rawList
        .map((item) =>
            WatchedMovieItem.fromJson(json.decode(item) as Map<String, dynamic>))
        .toList();
  }

  static bool isWatched(String movieId) {
    return historyNotifier.value.any((item) => item.movie.id == movieId);
  }

  static Future<bool> toggleWatched(Movie movie) async {
    final currentList = List<WatchedMovieItem>.from(historyNotifier.value);
    final index = currentList.indexWhere((item) => item.movie.id == movie.id);
    bool added;

    if (index >= 0) {
      currentList.removeAt(index);
      added = false;
    } else {
      currentList.insert(
        0,
        WatchedMovieItem(movie: movie, watchedAt: DateTime.now()),
      );
      added = true;
    }

    historyNotifier.value = currentList;
    await _persist(currentList);
    return added;
  }

  static Future<void> removeFromHistory(String movieId) async {
    final currentList = List<WatchedMovieItem>.from(historyNotifier.value)
      ..removeWhere((item) => item.movie.id == movieId);
    historyNotifier.value = currentList;
    await _persist(currentList);
  }

  static Future<void> clearHistory() async {
    historyNotifier.value = [];
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_storageKey);
  }

  static Future<void> _persist(List<WatchedMovieItem> list) async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = list.map((item) => json.encode(item.toJson())).toList();
    await prefs.setStringList(_storageKey, encoded);
  }
}

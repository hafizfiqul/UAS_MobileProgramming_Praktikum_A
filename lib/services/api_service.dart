import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/movie_model.dart';
import '../models/explore_model.dart';

class MoviePageResult {
  final List<Movie> movies;
  final List<MovieCharacter> characters;
  final bool hasNextPage;
  final int currentPage;
  final int total;

  MoviePageResult({
    required this.movies,
    required this.characters,
    required this.hasNextPage,
    required this.currentPage,
    required this.total,
  });
}

class ApiService {
  static const String _baseUrl = 'https://api.themoviedb.org/3';

  static const String _apiKey = String.fromEnvironment(
    'TMDB_API_KEY',
    defaultValue: '79fdf9d655f766a6fed3f99a71bdccb5',
  ); 

  Map<int, String>? _cachedGenreMap;

  void _ensureApiKey() {
    if (_apiKey.isEmpty || _apiKey == 'MASUKKAN_TMDB_API_KEY_ANDA') {
      throw Exception(
        'TMDB API Key belum diisi. Isi _apiKey di lib/services/api_service.dart '
        'atau jalankan dengan --dart-define=TMDB_API_KEY=KEY_ANDA',
      );
    }
  }

  Future<Map<int, String>> _getGenreMap() async {
    if (_cachedGenreMap != null) return _cachedGenreMap!;
    _ensureApiKey();

    try {
      final uri = Uri.parse(
        '$_baseUrl/genre/movie/list?api_key=$_apiKey&language=id-ID',
      );
      final response = await http.get(uri);
      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final genres = decoded['genres'] as List<dynamic>? ?? [];
        final map = <int, String>{};
        for (final g in genres) {
          final gMap = g as Map<String, dynamic>;
          final id = (gMap['id'] as num?)?.toInt();
          final name = gMap['name']?.toString() ?? '';
          if (id != null && name.isNotEmpty) {
            map[id] = name;
          }
        }
        _cachedGenreMap = map;
        return map;
      }
    } catch (_) {
      // Fallback empty map if genre endpoint fails
    }
    return {};
  }

  Future<MoviePageResult> fetchMoviesPage({
    int page = 1,
    int perPage = 20,
  }) async {
    _ensureApiKey();

    try {
      final genreMap = await _getGenreMap();

      final movieUri = Uri.parse(
        '$_baseUrl/discover/movie?api_key=$_apiKey&sort_by=popularity.desc&page=$page',
      );
      final personUri = Uri.parse(
        '$_baseUrl/person/popular?api_key=$_apiKey&page=$page',
      );

      final responses = await Future.wait([
        http.get(movieUri),
        http.get(personUri),
      ]);

      final movieRes = responses[0];
      final personRes = responses[1];

      if (movieRes.statusCode != 200) {
        throw Exception(
          'Gagal mengambil data film TMDB (Status Code: ${movieRes.statusCode})',
        );
      }

      final movieJson = json.decode(movieRes.body) as Map<String, dynamic>;
      final movieResults = movieJson['results'] as List<dynamic>? ?? [];
      final currentPage = (movieJson['page'] as num?)?.toInt() ?? page;
      final totalPages = (movieJson['total_pages'] as num?)?.toInt() ?? 1;
      final totalResults =
          (movieJson['total_results'] as num?)?.toInt() ?? movieResults.length;

      final movies = movieResults
          .map(
            (item) => Movie.fromTmdbJson(
              item as Map<String, dynamic>,
              genreMap: genreMap,
            ),
          )
          .toList();

      final characters = <MovieCharacter>[];
      if (personRes.statusCode == 200) {
        final personJson = json.decode(personRes.body) as Map<String, dynamic>;
        final personResults = personJson['results'] as List<dynamic>? ?? [];
        for (final item in personResults) {
          characters.add(
            MovieCharacter.fromTmdbJson(
              item as Map<String, dynamic>,
              genreMap: genreMap,
            ),
          );
        }
      }

      return MoviePageResult(
        movies: movies,
        characters: characters,
        hasNextPage: currentPage < totalPages,
        currentPage: currentPage,
        total: totalResults,
      );
    } catch (e) {
      throw Exception('Terjadi kesalahan koneksi ke server TMDB: $e');
    }
  }

  Future<List<Movie>> fetchMovies() async {
    final result = await fetchMoviesPage(page: 1);
    return result.movies;
  }

  Future<List<MovieCharacter>> fetchCharacters() async {
    final result = await fetchMoviesPage(page: 1);
    return result.characters;
  }

  Future<Movie> fetchMovieDetails(Movie movie) async {
    if (_apiKey.isEmpty || _apiKey == 'MASUKKAN_TMDB_API_KEY_ANDA') {
      return movie;
    }

    try {
      final uri = Uri.parse(
        '$_baseUrl/movie/${movie.id}?api_key=$_apiKey&append_to_response=credits,reviews',
      );
      final response = await http.get(uri);

      if (response.statusCode == 200) {
        final decoded = json.decode(response.body) as Map<String, dynamic>;
        final detailedMovie = Movie.fromTmdbJson(decoded);

        final reviewResults = ((decoded['reviews']
                as Map<String, dynamic>?)?['results'] as List<dynamic>?) ??
            [];
        final reviews = reviewResults
            .map((r) => MovieReview.fromTmdbJson(r as Map<String, dynamic>))
            .toList();

        return detailedMovie.copyWith(
          reviews: reviews,
        );
      }
    } catch (_) {
      // Fallback to existing movie object if network fails
    }
    return movie;
  }
}

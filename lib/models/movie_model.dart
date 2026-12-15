class MovieReview {
  final String id;
  final String reviewerName;
  final int score;
  final String summary;
  final String body;
  final int helpfulRating;

  MovieReview({
    required this.id,
    required this.reviewerName,
    required this.score,
    required this.summary,
    required this.body,
    required this.helpfulRating,
  });

  factory MovieReview.fromTmdbJson(Map<String, dynamic> json) {
    final authorDetails =
        json['author_details'] as Map<String, dynamic>? ?? {};
    final authorName = authorDetails['name']?.toString().trim() ?? '';
    final fallbackAuthor = json['author']?.toString().trim() ?? '';
    final reviewerName = authorName.isNotEmpty
        ? authorName
        : (fallbackAuthor.isNotEmpty ? fallbackAuthor : 'Pengguna TMDB');

    final rawRating = (authorDetails['rating'] as num?)?.toDouble() ?? 0;
    final int score = (rawRating * 10).round();

    final createdAt = json['created_at']?.toString() ?? '';
    final summary =
        createdAt.length >= 10 ? 'Diulas pada ${createdAt.substring(0, 10)}' : '';

    return MovieReview(
      id: json['id']?.toString() ?? '',
      reviewerName: reviewerName,
      score: score,
      summary: summary,
      body: Movie.stripHtml(json['content']?.toString() ?? ''),
      helpfulRating: 0,
    );
  }

  factory MovieReview.fromAniListJson(Map<String, dynamic> json) {
    final user = json['user'] as Map<String, dynamic>?;
    return MovieReview(
      id: json['id']?.toString() ?? '',
      reviewerName: user?['name']?.toString() ?? 'Pengguna',
      score: (json['score'] as num?)?.toInt() ?? 0,
      summary: json['summary']?.toString() ?? '',
      body: Movie.stripHtml(json['body']?.toString() ?? ''),
      helpfulRating: (json['rating'] as num?)?.toInt() ?? 0,
    );
  }

  factory MovieReview.fromJson(Map<String, dynamic> json) {
    return MovieReview(
      id: json['id']?.toString() ?? '',
      reviewerName: json['reviewerName']?.toString() ?? 'Pengguna',
      score: (json['score'] as num?)?.toInt() ?? 0,
      summary: json['summary']?.toString() ?? '',
      body: json['body']?.toString() ?? '',
      helpfulRating: (json['helpfulRating'] as num?)?.toInt() ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'reviewerName': reviewerName,
      'score': score,
      'summary': summary,
      'body': body,
      'helpfulRating': helpfulRating,
    };
  }
}

class Movie {
  final String id;
  final String title;
  final String originalTitle;
  final String image;
  final String movieBanner;
  final String description;
  final String director;
  final String producer;
  final String releaseDate;
  final String runningTime;
  final int score;
  final List<String> genres;
  final List<MovieReview> reviews;

  Movie({
    required this.id,
    required this.title,
    required this.originalTitle,
    required this.image,
    required this.movieBanner,
    required this.description,
    required this.director,
    required this.producer,
    required this.releaseDate,
    required this.runningTime,
    required this.score,
    required this.genres,
    required this.reviews,
  });

  static String stripHtml(String input) {
    return input
        .replaceAll(RegExp(r'<br\s*/?>', caseSensitive: false), '\n')
        .replaceAll(RegExp(r'<[^>]*>'), '')
        .replaceAll('&quot;', '"')
        .replaceAll('&amp;', '&')
        .replaceAll('&lt;', '<')
        .replaceAll('&gt;', '>')
        .trim();
  }

  Movie copyWith({
    String? director,
    String? producer,
    String? releaseDate,
    String? runningTime,
    int? score,
    List<String>? genres,
    List<MovieReview>? reviews,
  }) {
    return Movie(
      id: id,
      title: title,
      originalTitle: originalTitle,
      image: image,
      movieBanner: movieBanner,
      description: description,
      director: director ?? this.director,
      producer: producer ?? this.producer,
      releaseDate: releaseDate ?? this.releaseDate,
      runningTime: runningTime ?? this.runningTime,
      score: score ?? this.score,
      genres: genres ?? this.genres,
      reviews: reviews ?? this.reviews,
    );
  }

  factory Movie.fromTmdbJson(
    Map<String, dynamic> json, {
    Map<int, String> genreMap = const {},
  }) {
    final title = json['title']?.toString() ?? 'Tanpa Judul';
    final originalTitle = json['original_title']?.toString() ?? title;
    final overview = json['overview']?.toString().trim() ?? '';
    final posterPath = json['poster_path']?.toString() ?? '';
    final backdropPath = json['backdrop_path']?.toString() ?? '';
    final releaseDate = json['release_date']?.toString() ?? '';
    final year = releaseDate.length >= 4 ? releaseDate.substring(0, 4) : '-';
    final int apiScore =
        (((json['vote_average'] as num?)?.toDouble() ?? 0) * 10).round();

    final String poster =
        posterPath.isEmpty ? '' : 'https://image.tmdb.org/t/p/w500$posterPath';
    final String banner = backdropPath.isEmpty
        ? poster
        : 'https://image.tmdb.org/t/p/w1280$backdropPath';

    List<String> resolvedGenres = [];
    if (json['genres'] is List) {
      resolvedGenres = (json['genres'] as List<dynamic>)
          .map((g) => (g as Map<String, dynamic>)['name']?.toString() ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    } else if (json['genre_ids'] is List) {
      resolvedGenres = (json['genre_ids'] as List<dynamic>)
          .map((id) => genreMap[(id as num).toInt()] ?? '')
          .where((name) => name.isNotEmpty)
          .toList();
    }

    String director = '-';
    String producer = '-';
    final crew =
        ((json['credits'] as Map<String, dynamic>?)?['crew'] as List<dynamic>?) ??
            [];
    for (final member in crew) {
      final memberMap = member as Map<String, dynamic>;
      final job = (memberMap['job']?.toString() ?? '').toLowerCase();
      final name = memberMap['name']?.toString() ?? '';
      if (name.isEmpty) continue;
      if (director == '-' && job == 'director') {
        director = name;
      } else if (producer == '-' && job == 'producer') {
        producer = name;
      }
    }

    final runtime = json['runtime'] != null && (json['runtime'] as num) > 0
        ? json['runtime'].toString()
        : '-';

    return Movie(
      id: json['id']?.toString() ?? '',
      title: title,
      originalTitle: originalTitle,
      image: poster,
      movieBanner: banner,
      description:
          overview.isEmpty ? 'Sinopsis belum tersedia.' : stripHtml(overview),
      director: director,
      producer: producer,
      releaseDate: year,
      runningTime: runtime,
      score: apiScore,
      genres: resolvedGenres.isNotEmpty ? resolvedGenres : ['Film'],
      reviews: const [],
    );
  }

  factory Movie.fromAniListJson(Map<String, dynamic> json) {
    final titleObj = json['title'] as Map<String, dynamic>? ?? {};
    final String englishTitle = titleObj['english']?.toString() ?? '';
    final String romajiTitle = titleObj['romaji']?.toString() ?? 'Tanpa Judul';
    final String displayTitle =
        englishTitle.isNotEmpty ? englishTitle : romajiTitle;

    final coverObj = json['coverImage'] as Map<String, dynamic>? ?? {};
    final String poster =
        coverObj['extraLarge']?.toString() ?? coverObj['large']?.toString() ?? '';
    final String banner = json['bannerImage']?.toString() ?? poster;

    final startDate = json['startDate'] as Map<String, dynamic>? ?? {};
    final String year = startDate['year']?.toString() ?? '-';

    final rawGenres = (json['genres'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();

    final staffEdges =
        ((json['staff'] as Map<String, dynamic>?)?['edges'] as List<dynamic>?) ??
            [];
    String director = '-';
    String producer = '-';
    for (final edge in staffEdges) {
      final edgeMap = edge as Map<String, dynamic>;
      final role = (edgeMap['role']?.toString() ?? '').toLowerCase();
      final name =
          ((edgeMap['node'] as Map<String, dynamic>?)?['name']
                  as Map<String, dynamic>?)?['full']
              ?.toString();
      if (name == null || name.isEmpty) continue;
      if (director == '-' && role.contains('director') && !role.contains('adr')) {
        director = name;
      } else if (producer == '-' && role.contains('producer')) {
        producer = name;
      }
    }
    if (director == '-' && staffEdges.isNotEmpty) {
      director = (((staffEdges.first as Map<String, dynamic>)['node']
                  as Map<String, dynamic>?)?['name']
              as Map<String, dynamic>?)?['full']
          ?.toString() ??
          '-';
    }

    final reviewNodes = ((json['reviews'] as Map<String, dynamic>?)?['nodes']
            as List<dynamic>?) ??
        [];
    final List<MovieReview> apiReviews = reviewNodes
        .map((r) => MovieReview.fromAniListJson(r as Map<String, dynamic>))
        .toList();

    final int apiScore = (json['averageScore'] as num?)?.toInt() ??
        (json['meanScore'] as num?)?.toInt() ??
        0;

    return Movie(
      id: json['id']?.toString() ?? '',
      title: displayTitle,
      originalTitle: romajiTitle,
      image: poster,
      movieBanner: banner,
      description: stripHtml(
        json['description']?.toString() ?? 'Sinopsis tidak tersedia.',
      ),
      director: director,
      producer: producer,
      releaseDate: year,
      runningTime: json['duration']?.toString() ?? '0',
      score: apiScore,
      genres: rawGenres.isNotEmpty ? rawGenres : ['Movie'],
      reviews: apiReviews,
    );
  }

  factory Movie.fromJson(Map<String, dynamic> json) {
    final rawGenres = (json['genres'] as List<dynamic>? ?? [])
        .map((e) => e.toString())
        .toList();
    final rawReviews = (json['reviews'] as List<dynamic>? ?? [])
        .map((e) => MovieReview.fromJson(e as Map<String, dynamic>))
        .toList();

    return Movie(
      id: json['id']?.toString() ?? '',
      title: json['title']?.toString() ?? 'Tanpa Judul',
      originalTitle: json['originalTitle']?.toString() ?? '-',
      image: json['image']?.toString() ?? '',
      movieBanner: json['movieBanner']?.toString() ?? '',
      description: json['description']?.toString() ?? 'Sinopsis tidak tersedia.',
      director: json['director']?.toString() ?? '-',
      producer: json['producer']?.toString() ?? '-',
      releaseDate: json['releaseDate']?.toString() ?? '-',
      runningTime: json['runningTime']?.toString() ?? '0',
      score: (json['score'] as num?)?.toInt() ?? 0,
      genres: rawGenres,
      reviews: rawReviews,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'originalTitle': originalTitle,
      'image': image,
      'movieBanner': movieBanner,
      'description': description,
      'director': director,
      'producer': producer,
      'releaseDate': releaseDate,
      'runningTime': runningTime,
      'score': score,
      'genres': genres,
      'reviews': reviews.map((r) => r.toJson()).toList(),
    };
  }
}

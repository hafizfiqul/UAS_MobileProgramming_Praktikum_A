class MovieCharacter {
  final String id;
  final String name;
  final String gender;
  final String age;
  final String department;
  final String image;
  final String movieTitle;
  final List<String> movieCategories;

  MovieCharacter({
    required this.id,
    required this.name,
    required this.gender,
    required this.age,
    this.department = '-',
    required this.image,
    required this.movieTitle,
    required this.movieCategories,
  });

  factory MovieCharacter.fromTmdbJson(
    Map<String, dynamic> json, {
    Map<int, String> genreMap = const {},
  }) {
    final rawGender = (json['gender'] as num?)?.toInt() ?? 0;
    String genderLabel;
    switch (rawGender) {
      case 1:
        genderLabel = 'Perempuan';
        break;
      case 2:
        genderLabel = 'Laki-laki';
        break;
      case 3:
        genderLabel = 'Non-biner';
        break;
      default:
        genderLabel = 'Tidak diketahui';
    }

    final profilePath = json['profile_path']?.toString() ?? '';
    final imageUrl = profilePath.isEmpty
        ? ''
        : 'https://image.tmdb.org/t/p/w185$profilePath';

    final department =
        json['known_for_department']?.toString().trim() ?? 'Aktor/Kru';

    final knownFor = (json['known_for'] as List<dynamic>?) ?? [];
    final List<String> titles = [];
    final Set<String> categories = {};
    for (final item in knownFor) {
      final itemMap = item as Map<String, dynamic>;
      final t = (itemMap['title'] ?? itemMap['name'])?.toString().trim() ?? '';
      if (t.isNotEmpty) titles.add(t);

      final genreIds = (itemMap['genre_ids'] as List<dynamic>?) ?? [];
      for (final gid in genreIds) {
        final name = genreMap[(gid as num).toInt()];
        if (name != null && name.isNotEmpty) {
          categories.add(name);
        }
      }
    }

    return MovieCharacter(
      id: json['id']?.toString() ?? '',
      name: json['name']?.toString() ?? 'Tanpa Nama',
      gender: genderLabel,
      age: department,
      department: department,
      image: imageUrl,
      movieTitle: titles.isNotEmpty ? titles.take(2).join(', ') : '-',
      movieCategories:
          categories.isNotEmpty ? categories.toList() : ['Film'],
    );
  }

  factory MovieCharacter.fromAniListJson(
    Map<String, dynamic> json, {
    required String movieTitle,
    required List<String> movieCategories,
  }) {
    final nameObj = json['name'] as Map<String, dynamic>? ?? {};
    final imageObj = json['image'] as Map<String, dynamic>? ?? {};
    final rawAge = json['age']?.toString() ?? '';
    final rawGender = json['gender']?.toString() ?? '';

    return MovieCharacter(
      id: json['id']?.toString() ?? '',
      name: nameObj['full']?.toString() ?? 'Tanpa Nama',
      gender: rawGender.isEmpty ? 'Tidak diketahui' : rawGender,
      age: rawAge.isEmpty ? 'Tidak diketahui' : rawAge,
      image: imageObj['medium']?.toString() ?? '',
      movieTitle: movieTitle,
      movieCategories:
          movieCategories.isNotEmpty ? movieCategories : ['Movie'],
    );
  }
}

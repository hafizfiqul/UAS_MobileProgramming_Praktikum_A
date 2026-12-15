import 'package:flutter/material.dart';
import '../models/movie_model.dart';
import '../services/api_service.dart';
import '../services/watchlist_service.dart';
import '../services/favorites_service.dart';
import '../services/history_service.dart';
import '../services/notification_service.dart';

class DetailScreen extends StatefulWidget {
  final Movie movie;

  const DetailScreen({super.key, required this.movie});

  @override
  State<DetailScreen> createState() => _DetailScreenState();
}

class _DetailScreenState extends State<DetailScreen> {
  final ApiService _apiService = ApiService();
  late Movie _movie;
  bool _isLoadingDetails = true;

  @override
  void initState() {
    super.initState();
    _movie = widget.movie;
    _loadMovieDetails();
  }

  Future<void> _loadMovieDetails() async {
    final detailed = await _apiService.fetchMovieDetails(widget.movie);
    if (mounted) {
      setState(() {
        _movie = detailed;
        _isLoadingDetails = false;
      });
    }
  }

  Future<void> _scheduleReminder(BuildContext context) async {
    final TimeOfDay? pickedTime = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.now(),
      helpText: 'Pilih Jam Pengingat Menonton',
    );

    if (pickedTime != null && context.mounted) {
      final formattedJam =
          '${pickedTime.hour.toString().padLeft(2, '0')}:${pickedTime.minute.toString().padLeft(2, '0')}';

      await NotificationService.showNotification(
        title: 'Pengingat Jadwal Nonton Film',
        body:
            'Jadwal menonton "${_movie.title}" telah diatur pada pukul $formattedJam WIB.',
      );

      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(
              'Notifikasi pengingat "${_movie.title}" pukul $formattedJam aktif!',
            ),
          ),
        );
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_movie.title),
      ),
      body: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Image.network(
              _movie.movieBanner,
              width: double.infinity,
              height: 220,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) => Container(
                height: 220,
                color: Colors.grey.shade900,
                child: const Center(
                  child: Icon(Icons.movie, size: 64, color: Colors.white54),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(20.0),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(10),
                        child: Image.network(
                          _movie.image,
                          width: 105,
                          height: 155,
                          fit: BoxFit.cover,
                          errorBuilder: (_, __, ___) => Container(
                            width: 105,
                            height: 155,
                            color: Colors.grey.shade800,
                            child: const Icon(Icons.movie, size: 40),
                          ),
                        ),
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              _movie.title,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              _movie.originalTitle,
                              style: const TextStyle(
                                fontSize: 15,
                                fontStyle: FontStyle.italic,
                                color: Colors.amber,
                              ),
                            ),
                            const SizedBox(height: 10),
                            Wrap(
                              spacing: 6,
                              runSpacing: 6,
                              children: _movie.genres.map((genre) {
                                return Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 10,
                                    vertical: 4,
                                  ),
                                  decoration: BoxDecoration(
                                    color: Colors.amber.withValues(alpha: 0.15),
                                    border: Border.all(
                                      color: Colors.amber.withValues(alpha: 0.5),
                                    ),
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: Text(
                                    genre,
                                    style: const TextStyle(
                                      fontSize: 12,
                                      fontWeight: FontWeight.w600,
                                      color: Colors.amber,
                                    ),
                                  ),
                                );
                              }).toList(),
                            ),
                            const SizedBox(height: 10),
                            Text('Sutradara: ${_movie.director}'),
                            const SizedBox(height: 4),
                            Text('Produser: ${_movie.producer}'),
                            const SizedBox(height: 4),
                            Text(
                              'Rilis: ${_movie.releaseDate} • ${_movie.runningTime} Menit',
                              style: const TextStyle(color: Colors.white70),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),

                  // Baris 1: Watchlist & Favorit
                  Row(
                    children: [
                      Expanded(
                        child: ValueListenableBuilder<List<Movie>>(
                          valueListenable: WatchlistService.watchlistNotifier,
                          builder: (context, _, __) {
                            final saved = WatchlistService.isSaved(_movie.id);
                            return ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: saved
                                    ? Colors.grey.shade800
                                    : Colors.amber,
                                foregroundColor:
                                    saved ? Colors.amber : Colors.black,
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () async {
                                await WatchlistService.toggleWatchlist(_movie);
                              },
                              icon: Icon(
                                saved ? Icons.bookmark : Icons.bookmark_add,
                              ),
                              label: Text(
                                saved ? 'Di Watchlist' : '+ Watchlist',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: ValueListenableBuilder<List<Movie>>(
                          valueListenable: FavoritesService.favoritesNotifier,
                          builder: (context, _, __) {
                            final isFav =
                                FavoritesService.isFavorite(_movie.id);
                            return ElevatedButton.icon(
                              style: ElevatedButton.styleFrom(
                                backgroundColor: isFav
                                    ? Colors.redAccent.withValues(alpha: 0.2)
                                    : Colors.grey.shade800,
                                foregroundColor: isFav
                                    ? Colors.redAccent
                                    : Colors.white,
                                side: BorderSide(
                                  color: isFav
                                      ? Colors.redAccent
                                      : Colors.white24,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () async {
                                final added =
                                    await FavoritesService.toggleFavorite(
                                        _movie);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      duration: const Duration(seconds: 1),
                                      content: Text(
                                        added
                                            ? '"${_movie.title}" ditambahkan ke Favorit'
                                            : '"${_movie.title}" dihapus dari Favorit',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: Icon(
                                isFav
                                    ? Icons.favorite
                                    : Icons.favorite_border,
                              ),
                              label: Text(
                                isFav ? 'Difavoritkan' : '+ Favorit',
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),

                  // Baris 2: Tandai Sudah Ditonton & Ingatkan Nonton
                  Row(
                    children: [
                      Expanded(
                        child: ValueListenableBuilder<List<WatchedMovieItem>>(
                          valueListenable: HistoryService.historyNotifier,
                          builder: (context, _, __) {
                            final watched = HistoryService.isWatched(_movie.id);
                            return OutlinedButton.icon(
                              style: OutlinedButton.styleFrom(
                                backgroundColor: watched
                                    ? Colors.greenAccent.withValues(alpha: 0.15)
                                    : null,
                                foregroundColor: watched
                                    ? Colors.greenAccent
                                    : Colors.white,
                                side: BorderSide(
                                  color: watched
                                      ? Colors.greenAccent
                                      : Colors.white38,
                                ),
                                padding:
                                    const EdgeInsets.symmetric(vertical: 12),
                              ),
                              onPressed: () async {
                                final added =
                                    await HistoryService.toggleWatched(_movie);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      duration: const Duration(seconds: 1),
                                      content: Text(
                                        added
                                            ? '"${_movie.title}" dicatat ke Histori Ditonton'
                                            : '"${_movie.title}" dihapus dari Histori Ditonton',
                                      ),
                                    ),
                                  );
                                }
                              },
                              icon: Icon(
                                watched
                                    ? Icons.check_circle
                                    : Icons.visibility_outlined,
                              ),
                              label: Text(
                                watched ? 'Sudah Ditonton' : 'Tandai Ditonton',
                              ),
                            );
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: OutlinedButton.icon(
                          style: OutlinedButton.styleFrom(
                            foregroundColor: Colors.amber,
                            side: const BorderSide(color: Colors.amber),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          onPressed: () => _scheduleReminder(context),
                          icon: const Icon(Icons.notifications_active),
                          label: const Text('Ingatkan Nonton'),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 20),

                  // Kotak Rating & Ulasan dari API
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: Colors.grey.shade900,
                      borderRadius: BorderRadius.circular(12),
                      border: Border.all(
                        color: Colors.amber.withValues(alpha: 0.4),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            const Icon(
                              Icons.reviews,
                              color: Colors.amber,
                              size: 22,
                            ),
                            const SizedBox(width: 8),
                            const Expanded(
                              child: Text(
                                'Rating & Ulasan API',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: Colors.amber,
                                borderRadius: BorderRadius.circular(8),
                              ),
                              child: Text(
                                'Rating: ${_movie.score}/100',
                                style: const TextStyle(
                                  color: Colors.black,
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        if (_isLoadingDetails && _movie.reviews.isEmpty)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 8),
                            child: Row(
                              children: [
                                SizedBox(
                                  width: 16,
                                  height: 16,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.amber,
                                  ),
                                ),
                                SizedBox(width: 10),
                                Text(
                                  'Memuat ulasan dari API TMDB...',
                                  style: TextStyle(
                                    fontSize: 13,
                                    color: Colors.white60,
                                  ),
                                ),
                              ],
                            ),
                          )
                        else if (_movie.reviews.isEmpty)
                          const Text(
                            'Belum ada ulasan pengguna dari API untuk film ini.',
                            style: TextStyle(
                              fontSize: 14,
                              color: Colors.white60,
                            ),
                          )
                        else
                          Column(
                            children: _movie.reviews.map((review) {
                              return Container(
                                margin: const EdgeInsets.only(bottom: 10),
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.black26,
                                  borderRadius: BorderRadius.circular(10),
                                  border: Border.all(color: Colors.white12),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Row(
                                      children: [
                                        const Icon(
                                          Icons.person_outline,
                                          size: 16,
                                          color: Colors.amber,
                                        ),
                                        const SizedBox(width: 6),
                                        Expanded(
                                          child: Text(
                                            review.reviewerName,
                                            style: const TextStyle(
                                              fontWeight: FontWeight.bold,
                                              fontSize: 13,
                                            ),
                                          ),
                                        ),
                                        Container(
                                          padding: const EdgeInsets.symmetric(
                                            horizontal: 8,
                                            vertical: 2,
                                          ),
                                          decoration: BoxDecoration(
                                            color: Colors.greenAccent
                                                .withValues(alpha: 0.15),
                                            borderRadius:
                                                BorderRadius.circular(6),
                                          ),
                                          child: Text(
                                            'Skor ${review.score}/100',
                                            style: const TextStyle(
                                              fontSize: 11,
                                              fontWeight: FontWeight.bold,
                                              color: Colors.greenAccent,
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    if (review.summary.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        review.summary,
                                        style: const TextStyle(
                                          fontSize: 13,
                                          fontWeight: FontWeight.w600,
                                          color: Colors.amberAccent,
                                        ),
                                      ),
                                    ],
                                    if (review.body.isNotEmpty) ...[
                                      const SizedBox(height: 6),
                                      Text(
                                        review.body,
                                        maxLines: 5,
                                        overflow: TextOverflow.ellipsis,
                                        style: const TextStyle(
                                          fontSize: 12,
                                          height: 1.45,
                                          color: Colors.white70,
                                        ),
                                      ),
                                    ],
                                  ],
                                ),
                              );
                            }).toList(),
                          ),
                      ],
                    ),
                  ),

                  const Divider(height: 36),
                  const Text(
                    'Sinopsis Film',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    _movie.description,
                    style: const TextStyle(
                      fontSize: 15,
                      height: 1.6,
                      color: Colors.white70,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

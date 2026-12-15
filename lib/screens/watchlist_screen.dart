import 'package:flutter/material.dart';
import '../models/movie_model.dart';
import '../services/watchlist_service.dart';
import '../services/notification_service.dart';
import 'detail_screen.dart';

class WatchlistScreen extends StatelessWidget {
  const WatchlistScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Watchlist & Notifikasi',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Kirim Notifikasi Rekomendasi Film',
            icon: const Icon(Icons.notification_add, color: Colors.amber),
            onPressed: () async {
              final list = WatchlistService.watchlistNotifier.value;
              final titleMovie = list.isNotEmpty
                  ? list.first.title
                  : 'My Neighbor Totoro (Skor 93%)';
              await NotificationService.showNotification(
                title: 'Rekomendasi Nonton CineCatalog',
                body:
                    'Waktunya bersantai! Jangan lupa tonton "$titleMovie" hari ini.',
              );
              if (context.mounted) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('Notifikasi rekomendasi film telah dikirim!'),
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(14),
        children: [
          // Bagian 1: Daftar Film Tersimpan (Watchlist)
          Row(
            children: [
              const Icon(Icons.bookmarks, color: Colors.amber),
              const SizedBox(width: 8),
              const Text(
                'Daftar Tontonan Saya (Watchlist)',
                style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
              ),
            ],
          ),
          const SizedBox(height: 10),
          ValueListenableBuilder<List<Movie>>(
            valueListenable: WatchlistService.watchlistNotifier,
            builder: (context, savedMovies, _) {
              if (savedMovies.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Belum ada film di Watchlist. Tekan ikon bookmark pada kartu film atau halaman detail untuk menyimpannya.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60),
                  ),
                );
              }

              return Column(
                children: savedMovies.map((movie) {
                  return Card(
                    margin: const EdgeInsets.only(bottom: 10),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: ListTile(
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (_) => DetailScreen(movie: movie),
                          ),
                        );
                      },
                      leading: ClipRRect(
                        borderRadius: BorderRadius.circular(8),
                        child: Image.network(
                          movie.image,
                          width: 48,
                          height: 68,
                          fit: BoxFit.cover,
                        ),
                      ),
                      title: Text(
                        movie.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Rating: ${movie.score}/100 • ${movie.runningTime} Menit',
                        style: const TextStyle(fontSize: 12),
                      ),
                      trailing: IconButton(
                        icon: const Icon(Icons.delete_outline,
                            color: Colors.redAccent),
                        tooltip: 'Hapus dari Watchlist',
                        onPressed: () => WatchlistService.toggleWatchlist(movie),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),

          const Divider(height: 36),

          // Bagian 2: Riwayat Notifikasi Pengingat & Rekomendasi
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Row(
                children: [
                  Icon(Icons.notifications_active, color: Colors.amber),
                  SizedBox(width: 8),
                  Text(
                    'Riwayat Notifikasi',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.bold),
                  ),
                ],
              ),
              TextButton(
                onPressed: NotificationService.clearHistory,
                child: const Text('Bersihkan'),
              ),
            ],
          ),
          const SizedBox(height: 8),
          ValueListenableBuilder<List<AppNotificationItem>>(
            valueListenable: NotificationService.historyNotifier,
            builder: (context, history, _) {
              if (history.isEmpty) {
                return Container(
                  padding: const EdgeInsets.all(20),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Text(
                    'Belum ada notifikasi. Gunakan tombol "Ingatkan Nonton" di halaman detail film atau ikon lonceng+ di pojok kanan atas.',
                    textAlign: TextAlign.center,
                    style: TextStyle(color: Colors.white60),
                  ),
                );
              }

              return Column(
                children: history.map((item) {
                  return Card(
                    color: Colors.grey.shade900,
                    margin: const EdgeInsets.only(bottom: 8),
                    child: ListTile(
                      leading: const Icon(
                        Icons.movie_creation_outlined,
                        color: Colors.amber,
                      ),
                      title: Text(
                        item.title,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                        ),
                      ),
                      subtitle: Text(
                        '${item.body}\nWaktu: ${item.time}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                    ),
                  );
                }).toList(),
              );
            },
          ),
        ],
      ),
    );
  }
}
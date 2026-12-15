import 'package:flutter/material.dart';
import '../models/movie_model.dart';
import '../services/profile_service.dart';
import '../services/auth_service.dart';
import '../services/history_service.dart';
import '../services/favorites_service.dart';
import '../services/watchlist_service.dart';
import 'detail_screen.dart';

class ProfileScreen extends StatelessWidget {
  const ProfileScreen({super.key});

  Future<void> _showEditProfileDialog(
    BuildContext context,
    UserProfile current,
  ) async {
    await showDialog<void>(
      context: context,
      builder: (dialogContext) => _EditProfileDialog(current: current),
    );
  }

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2,
      child: Scaffold(
        appBar: AppBar(
          title: const Text(
            'Profil Saya',
            style: TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          actions: [
            ValueListenableBuilder<UserProfile>(
              valueListenable: ProfileService.profileNotifier,
              builder: (context, profile, _) {
                return IconButton(
                  tooltip: 'Edit Profil',
                  icon: const Icon(Icons.edit, color: Colors.amber),
                  onPressed: () => _showEditProfileDialog(context, profile),
                );
              },
            ),
            IconButton(
              tooltip: 'Keluar (Logout)',
              icon: const Icon(Icons.logout, color: Colors.redAccent),
              onPressed: () async {
                final confirmed = await showDialog<bool>(
                  context: context,
                  builder: (dialogContext) => AlertDialog(
                    title: const Text('Keluar Akun'),
                    content: const Text('Apakah Anda yakin ingin keluar?'),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(dialogContext, false),
                        child: const Text('Batal'),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          foregroundColor: Colors.white,
                        ),
                        onPressed: () => Navigator.pop(dialogContext, true),
                        child: const Text('Keluar'),
                      ),
                    ],
                  ),
                );
                if (confirmed == true) {
                  await AuthService.logout();
                }
              },
            ),
          ],
        ),
        body: Column(
          children: [
            // Kartu Header Profil & Statistik
            ValueListenableBuilder<UserProfile>(
              valueListenable: ProfileService.profileNotifier,
              builder: (context, profile, _) {
                return Container(
                  width: double.infinity,
                  margin: const EdgeInsets.fromLTRB(14, 12, 14, 8),
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: Colors.grey.shade900,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(
                      color: Colors.amber.withValues(alpha: 0.35),
                    ),
                  ),
                  child: Column(
                    children: [
                      Row(
                        children: [
                          CircleAvatar(
                            radius: 32,
                            backgroundColor: Colors.amber.withValues(alpha: 0.2),
                            child: const Icon(
                              Icons.person,
                              size: 36,
                              color: Colors.amber,
                            ),
                          ),
                          const SizedBox(width: 14),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  profile.name,
                                  style: const TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                Text(
                                  profile.username,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    color: Colors.amber,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  profile.bio,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: Colors.white70,
                                  ),
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Genre Favorit: ${profile.favoriteGenre}',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: Colors.tealAccent,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          Expanded(
                            child: ValueListenableBuilder<List<WatchedMovieItem>>(
                              valueListenable: HistoryService.historyNotifier,
                              builder: (_, list, __) => _StatBox(
                                icon: Icons.history,
                                label: 'Ditonton',
                                count: list.length,
                                color: Colors.greenAccent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ValueListenableBuilder<List<Movie>>(
                              valueListenable:
                                  FavoritesService.favoritesNotifier,
                              builder: (_, list, __) => _StatBox(
                                icon: Icons.favorite,
                                label: 'Favorit',
                                count: list.length,
                                color: Colors.redAccent,
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Expanded(
                            child: ValueListenableBuilder<List<Movie>>(
                              valueListenable:
                                  WatchlistService.watchlistNotifier,
                              builder: (_, list, __) => _StatBox(
                                icon: Icons.bookmarks,
                                label: 'Watchlist',
                                count: list.length,
                                color: Colors.amber,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                );
              },
            ),

            const TabBar(
              indicatorColor: Colors.amber,
              labelColor: Colors.amber,
              unselectedLabelColor: Colors.white60,
              tabs: [
                Tab(
                  icon: Icon(Icons.history),
                  text: 'Histori Ditonton',
                ),
                Tab(
                  icon: Icon(Icons.favorite),
                  text: 'Daftar Favorit',
                ),
              ],
            ),

            Expanded(
              child: TabBarView(
                children: [
                  _buildHistoryTab(context),
                  _buildFavoritesTab(context),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHistoryTab(BuildContext context) {
    return ValueListenableBuilder<List<WatchedMovieItem>>(
      valueListenable: HistoryService.historyNotifier,
      builder: (context, history, _) {
        if (history.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Belum ada histori film yang ditonton.\nBuka detail film lalu tekan "Tandai Ditonton".',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60),
              ),
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${history.length} Film Ditonton',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: HistoryService.clearHistory,
                    icon: const Icon(Icons.delete_sweep, size: 18),
                    label: const Text('Hapus Semua'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: history.length,
                itemBuilder: (context, index) {
                  final item = history[index];
                  final movie = item.movie;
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
                          errorBuilder: (_, __, ___) => Container(
                            width: 48,
                            height: 68,
                            color: Colors.grey.shade800,
                            child: const Icon(Icons.movie),
                          ),
                        ),
                      ),
                      title: Text(
                        movie.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Rating: ${movie.score}/100\nDitonton: ${item.formattedDate}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.delete_outline,
                          color: Colors.redAccent,
                        ),
                        tooltip: 'Hapus dari Histori',
                        onPressed: () =>
                            HistoryService.removeFromHistory(movie.id),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }

  Widget _buildFavoritesTab(BuildContext context) {
    return ValueListenableBuilder<List<Movie>>(
      valueListenable: FavoritesService.favoritesNotifier,
      builder: (context, favorites, _) {
        if (favorites.isEmpty) {
          return const Center(
            child: Padding(
              padding: EdgeInsets.all(24),
              child: Text(
                'Daftar favorit masih kosong.\nTekan ikon hati pada kartu atau halaman detail film untuk menambahkannya.',
                textAlign: TextAlign.center,
                style: TextStyle(color: Colors.white60),
              ),
            ),
          );
        }

        return Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(14, 8, 14, 0),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    '${favorites.length} Film Favorit',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: Colors.white70,
                    ),
                  ),
                  TextButton.icon(
                    onPressed: FavoritesService.clearFavorites,
                    icon: const Icon(Icons.delete_sweep, size: 18),
                    label: const Text('Bersihkan'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView.builder(
                padding: const EdgeInsets.all(12),
                itemCount: favorites.length,
                itemBuilder: (context, index) {
                  final movie = favorites[index];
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
                          errorBuilder: (_, __, ___) => Container(
                            width: 48,
                            height: 68,
                            color: Colors.grey.shade800,
                            child: const Icon(Icons.movie),
                          ),
                        ),
                      ),
                      title: Text(
                        movie.title,
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: Text(
                        'Rating: ${movie.score}/100 • ${movie.genres.take(2).join(', ')}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      trailing: IconButton(
                        icon: const Icon(
                          Icons.favorite,
                          color: Colors.redAccent,
                        ),
                        tooltip: 'Hapus dari Favorit',
                        onPressed: () =>
                            FavoritesService.toggleFavorite(movie),
                      ),
                    ),
                  );
                },
              ),
            ),
          ],
        );
      },
    );
  }
}

class _StatBox extends StatelessWidget {
  final IconData icon;
  final String label;
  final int count;
  final Color color;

  const _StatBox({
    required this.icon,
    required this.label,
    required this.count,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 10, horizontal: 8),
      decoration: BoxDecoration(
        color: Colors.black26,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 4),
          Text(
            '$count',
            style: TextStyle(
              fontSize: 16,
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.white70),
          ),
        ],
      ),
    );
  }
}

class _EditProfileDialog extends StatefulWidget {
  final UserProfile current;

  const _EditProfileDialog({required this.current});

  @override
  State<_EditProfileDialog> createState() => _EditProfileDialogState();
}

class _EditProfileDialogState extends State<_EditProfileDialog> {
  late final TextEditingController _nameController;
  late final TextEditingController _usernameController;
  late final TextEditingController _bioController;
  late final TextEditingController _genreController;

  @override
  void initState() {
    super.initState();
    _nameController = TextEditingController(text: widget.current.name);
    _usernameController = TextEditingController(text: widget.current.username);
    _bioController = TextEditingController(text: widget.current.bio);
    _genreController = TextEditingController(text: widget.current.favoriteGenre);
  }

  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _bioController.dispose();
    _genreController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Edit Profil'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            TextField(
              controller: _nameController,
              decoration: const InputDecoration(labelText: 'Nama Lengkap'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _usernameController,
              decoration: const InputDecoration(labelText: 'Username'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _bioController,
              maxLines: 2,
              decoration: const InputDecoration(labelText: 'Bio'),
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _genreController,
              decoration: const InputDecoration(labelText: 'Genre Favorit'),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Batal'),
        ),
        ElevatedButton(
          style: ElevatedButton.styleFrom(
            backgroundColor: Colors.amber,
            foregroundColor: Colors.black,
          ),
          onPressed: () async {
            final updated = UserProfile(
              name: _nameController.text.trim().isEmpty
                  ? widget.current.name
                  : _nameController.text.trim(),
              username: _usernameController.text.trim().isEmpty
                  ? widget.current.username
                  : _usernameController.text.trim(),
              bio: _bioController.text.trim().isEmpty
                  ? widget.current.bio
                  : _bioController.text.trim(),
              favoriteGenre: _genreController.text.trim().isEmpty
                  ? widget.current.favoriteGenre
                  : _genreController.text.trim(),
            );
            await ProfileService.updateProfile(updated);
            if (context.mounted) {
              Navigator.pop(context);
            }
          },
          child: const Text('Simpan'),
        ),
      ],
    );
  }
}

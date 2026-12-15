import 'package:flutter/material.dart';
import '../models/movie_model.dart';
import '../services/api_service.dart';
import '../services/watchlist_service.dart';
import '../services/favorites_service.dart';
import '../services/notification_service.dart';
import 'detail_screen.dart';

class HomeScreen extends StatefulWidget {
  final VoidCallback onOpenNotifications;

  const HomeScreen({super.key, required this.onOpenNotifications});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final ApiService _apiService = ApiService();
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  final List<Movie> _movies = [];
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  bool _hasNextPage = false;
  int _currentPage = 1;
  String? _errorMessage;

  String _searchQuery = '';
  String _selectedGenre = 'Semua';

  @override
  void initState() {
    super.initState();
    _scrollController.addListener(_onScroll);
    _loadInitialMovies();
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
            _scrollController.position.maxScrollExtent - 300 &&
        !_isLoadingMore &&
        _hasNextPage) {
      _loadMoreMovies();
    }
  }

  Future<void> _loadInitialMovies() async {
    setState(() {
      _isInitialLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.fetchMoviesPage(page: 1, perPage: 50);
      if (!mounted) return;
      setState(() {
        _movies
          ..clear()
          ..addAll(result.movies);
        _currentPage = result.currentPage;
        _hasNextPage = result.hasNextPage;
        _isInitialLoading = false;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = e.toString();
        _isInitialLoading = false;
      });
    }
  }

  Future<void> _loadMoreMovies() async {
    if (_isLoadingMore || !_hasNextPage) return;
    setState(() {
      _isLoadingMore = true;
    });

    try {
      final result = await _apiService.fetchMoviesPage(
        page: _currentPage + 1,
        perPage: 50,
      );
      if (!mounted) return;
      final existingIds = _movies.map((m) => m.id).toSet();
      final newMovies =
          result.movies.where((m) => !existingIds.contains(m.id)).toList();

      setState(() {
        _movies.addAll(newMovies);
        _currentPage = result.currentPage;
        _hasNextPage = result.hasNextPage;
        _isLoadingMore = false;
      });
    } catch (_) {
      if (!mounted) return;
      setState(() {
        _isLoadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(Icons.movie_filter, color: Colors.amber),
            SizedBox(width: 8),
            Text(
              'CineCatalog',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
          ],
        ),
        centerTitle: true,
        actions: [
          ValueListenableBuilder<List<AppNotificationItem>>(
            valueListenable: NotificationService.historyNotifier,
            builder: (context, items, _) {
              return IconButton(
                tooltip: 'Riwayat Notifikasi',
                onPressed: widget.onOpenNotifications,
                icon: Badge(
                  isLabelVisible: items.isNotEmpty,
                  label: Text('${items.length}'),
                  child: const Icon(Icons.notifications_outlined),
                ),
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang',
            onPressed: _loadInitialMovies,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
            child: TextField(
              controller: _searchController,
              onChanged: (value) {
                setState(() {
                  _searchQuery = value.toLowerCase();
                });
              },
              decoration: InputDecoration(
                hintText: 'Cari judul film, genre, atau sutradara...',
                prefixIcon: const Icon(Icons.search, color: Colors.amber),
                suffixIcon: _searchQuery.isNotEmpty
                    ? IconButton(
                        icon: const Icon(Icons.clear),
                        onPressed: () {
                          _searchController.clear();
                          setState(() {
                            _searchQuery = '';
                          });
                        },
                      )
                    : null,
                filled: true,
                fillColor: Colors.grey.shade900,
                contentPadding: const EdgeInsets.symmetric(vertical: 0),
                border: OutlineInputBorder(
                  borderRadius: BorderRadius.circular(12),
                  borderSide: BorderSide.none,
                ),
              ),
            ),
          ),
          Expanded(
            child: _buildBody(),
          ),
        ],
      ),
    );
  }

  Widget _buildBody() {
    if (_isInitialLoading) {
      return const Center(
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            CircularProgressIndicator(color: Colors.amber),
            SizedBox(height: 16),
            Text('Memuat daftar film dari server...'),
          ],
        ),
      );
    }

    if (_errorMessage != null && _movies.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const Icon(
                Icons.wifi_off_rounded,
                color: Colors.redAccent,
                size: 64,
              ),
              const SizedBox(height: 16),
              const Text(
                'Gagal Memuat Data Film',
                style: TextStyle(
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                _errorMessage!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
              const SizedBox(height: 20),
              ElevatedButton.icon(
                onPressed: _loadInitialMovies,
                icon: const Icon(Icons.refresh),
                label: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final Set<String> genreSet = {'Semua'};
    for (final m in _movies) {
      genreSet.addAll(m.genres);
    }
    final genreFilters = genreSet.toList();
    final activeGenre =
        genreFilters.contains(_selectedGenre) ? _selectedGenre : 'Semua';

    final filteredMovies = _movies.where((movie) {
      final matchGenreFilter =
          activeGenre == 'Semua' || movie.genres.contains(activeGenre);
      final matchTitle = movie.title.toLowerCase().contains(_searchQuery);
      final matchDirector = movie.director.toLowerCase().contains(_searchQuery);
      final matchGenreQuery = movie.genres.any(
        (g) => g.toLowerCase().contains(_searchQuery),
      );
      return matchGenreFilter &&
          (matchTitle || matchDirector || matchGenreQuery);
    }).toList();

    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: genreFilters.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final genre = genreFilters[index];
              final isSelected = activeGenre == genre;
              return ChoiceChip(
                label: Text(genre),
                selected: isSelected,
                selectedColor: Colors.amber,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedGenre = genre;
                  });
                },
              );
            },
          ),
        ),
        if (_hasNextPage && !_isLoadingMore)
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 4),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                InkWell(
                  onTap: _loadMoreMovies,
                  child: const Text(
                    'Muat Lagi',
                    style: TextStyle(
                      fontSize: 12,
                      color: Colors.amber,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
          )
        else
          const SizedBox(height: 4),
        Expanded(
          child: filteredMovies.isEmpty
              ? const Center(
                  child: Text(
                    'Tidak ada film yang sesuai filter atau pencarian.',
                    style: TextStyle(color: Colors.white70),
                  ),
                )
              : RefreshIndicator(
                  onRefresh: _loadInitialMovies,
                  child: ListView.builder(
                    controller: _scrollController,
                    padding: const EdgeInsets.all(12),
                    itemCount:
                        filteredMovies.length + (_hasNextPage ? 1 : 0),
                    itemBuilder: (context, index) {
                      if (index >= filteredMovies.length) {
                        return Padding(
                          padding: const EdgeInsets.symmetric(vertical: 16),
                          child: Center(
                            child: _isLoadingMore
                                ? const CircularProgressIndicator(
                                    color: Colors.amber,
                                  )
                                : OutlinedButton.icon(
                                    onPressed: _loadMoreMovies,
                                    icon: const Icon(Icons.download),
                                    label: const Text('Muat Film Lainnya'),
                                  ),
                          ),
                        );
                      }
                      return _buildMovieCard(context, filteredMovies[index]);
                    },
                  ),
                ),
        ),
      ],
    );
  }

  Widget _buildMovieCard(BuildContext context, Movie movie) {
    return Card(
      margin: const EdgeInsets.only(bottom: 14),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
      ),
      elevation: 4,
      child: InkWell(
        borderRadius: BorderRadius.circular(14),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => DetailScreen(movie: movie),
            ),
          );
        },
        child: Padding(
          padding: const EdgeInsets.all(12.0),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              ClipRRect(
                borderRadius: BorderRadius.circular(10),
                child: Image.network(
                  movie.image,
                  width: 90,
                  height: 135,
                  fit: BoxFit.cover,
                  errorBuilder: (_, __, ___) => Container(
                    width: 90,
                    height: 135,
                    color: Colors.grey.shade800,
                    child: const Icon(Icons.movie, size: 40),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Text(
                            movie.title,
                            style: const TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                        const SizedBox(width: 4),
                        ValueListenableBuilder<List<Movie>>(
                          valueListenable: FavoritesService.favoritesNotifier,
                          builder: (context, _, __) {
                            final isFav = FavoritesService.isFavorite(movie.id);
                            return InkWell(
                              onTap: () async {
                                final added =
                                    await FavoritesService.toggleFavorite(movie);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      duration: const Duration(seconds: 1),
                                      content: Text(
                                        added
                                            ? '"${movie.title}" ditambahkan ke Favorit'
                                            : '"${movie.title}" dihapus dari Favorit',
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Icon(
                                isFav ? Icons.favorite : Icons.favorite_border,
                                color: isFav ? Colors.redAccent : Colors.white60,
                                size: 22,
                              ),
                            );
                          },
                        ),
                        const SizedBox(width: 8),
                        ValueListenableBuilder<List<Movie>>(
                          valueListenable: WatchlistService.watchlistNotifier,
                          builder: (context, _, __) {
                            final saved = WatchlistService.isSaved(movie.id);
                            return InkWell(
                              onTap: () async {
                                final added =
                                    await WatchlistService.toggleWatchlist(movie);
                                if (context.mounted) {
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(
                                      duration: const Duration(seconds: 1),
                                      content: Text(
                                        added
                                            ? '"${movie.title}" ditambahkan ke Watchlist'
                                            : '"${movie.title}" dihapus dari Watchlist',
                                      ),
                                    ),
                                  );
                                }
                              },
                              child: Icon(
                                saved ? Icons.bookmark : Icons.bookmark_border,
                                color: saved ? Colors.amber : Colors.white60,
                                size: 22,
                              ),
                            );
                          },
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Wrap(
                      spacing: 6,
                      runSpacing: 4,
                      children: movie.genres.take(3).map((genre) {
                        return Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 2,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey.shade800,
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Text(
                            genre,
                            style: const TextStyle(
                              fontSize: 11,
                              color: Colors.white,
                            ),
                          ),
                        );
                      }).toList(),
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 3,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.amber.withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(6),
                          ),
                          child: Row(
                            children: [
                              const Icon(
                                Icons.star,
                                color: Colors.amber,
                                size: 15,
                              ),
                              const SizedBox(width: 4),
                              Text(
                                '${movie.score}/100',
                                style: const TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.bold,
                                  color: Colors.amber,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 6),
                    Text(
                      'Sutradara: ${movie.director} • ${movie.releaseDate}',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 12,
                        color: Colors.white60,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

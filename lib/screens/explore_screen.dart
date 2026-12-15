import 'package:flutter/material.dart';
import '../models/explore_model.dart';
import '../services/api_service.dart';

class ExploreScreen extends StatefulWidget {
  const ExploreScreen({super.key});

  @override
  State<ExploreScreen> createState() => _ExploreScreenState();
}

class _ExploreScreenState extends State<ExploreScreen> {
  final ApiService _apiService = ApiService();
  final ScrollController _charsScrollController = ScrollController();

  final List<MovieCharacter> _characters = [];
  bool _isInitialLoading = true;
  bool _isLoadingMore = false;
  bool _hasNextPage = false;
  int _currentPage = 1;
  String? _errorMessage;

  String _filterQuery = '';
  String _selectedCategory = 'Semua';

  @override
  void initState() {
    super.initState();
    _charsScrollController.addListener(_onScrollChars);
    _loadInitialData();
  }

  @override
  void dispose() {
    _charsScrollController.dispose();
    super.dispose();
  }

  void _onScrollChars() {
    if (_charsScrollController.position.pixels >=
            _charsScrollController.position.maxScrollExtent - 300 &&
        !_isLoadingMore &&
        _hasNextPage) {
      _loadMoreData();
    }
  }

  Future<void> _loadInitialData() async {
    setState(() {
      _isInitialLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _apiService.fetchMoviesPage(page: 1, perPage: 50);
      if (!mounted) return;
      setState(() {
        _characters
          ..clear()
          ..addAll(result.characters);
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

  Future<void> _loadMoreData() async {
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

      final existingCharIds = _characters.map((c) => c.id).toSet();

      setState(() {
        _characters.addAll(
          result.characters.where((c) => !existingCharIds.contains(c.id)),
        );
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
        title: const Text(
          'Eksplorasi Karakter Film',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            tooltip: 'Muat Ulang Data API',
            onPressed: _loadInitialData,
          ),
        ],
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 6),
            child: TextField(
              onChanged: (val) =>
                  setState(() => _filterQuery = val.toLowerCase()),
              decoration: InputDecoration(
                hintText: 'Cari nama karakter, judul film, atau kategori...',
                prefixIcon: const Icon(Icons.search, color: Colors.amber),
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
            child: _buildContent(),
          ),
        ],
      ),
    );
  }

  Widget _buildContent() {
    if (_isInitialLoading) {
      return const Center(
        child: CircularProgressIndicator(color: Colors.amber),
      );
    }

    if (_errorMessage != null && _characters.isEmpty) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Gagal memuat data: $_errorMessage',
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 12),
              ElevatedButton(
                onPressed: _loadInitialData,
                child: const Text('Coba Lagi'),
              ),
            ],
          ),
        ),
      );
    }

    final Set<String> categorySet = {'Semua'};
    for (final c in _characters) {
      categorySet.addAll(c.movieCategories);
    }
    final categories = categorySet.toList();
    final activeCategory =
        categories.contains(_selectedCategory) ? _selectedCategory : 'Semua';

    return Column(
      children: [
        SizedBox(
          height: 44,
          child: ListView.separated(
            padding: const EdgeInsets.symmetric(horizontal: 12),
            scrollDirection: Axis.horizontal,
            itemCount: categories.length,
            separatorBuilder: (_, _) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = activeCategory == category;
              return ChoiceChip(
                label: Text(category),
                selected: isSelected,
                selectedColor: Colors.amber,
                labelStyle: TextStyle(
                  color: isSelected ? Colors.black : Colors.white,
                  fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
                  fontSize: 12,
                ),
                onSelected: (_) {
                  setState(() {
                    _selectedCategory = category;
                  });
                },
              );
            },
          ),
        ),
        const SizedBox(height: 4),
        Expanded(
          child: _buildCharactersList(activeCategory),
        ),
      ],
    );
  }

  Widget _buildCharactersList(String activeCategory) {
    final people = _characters.where((person) {
      final matchCategory = activeCategory == 'Semua' ||
          person.movieCategories.contains(activeCategory);
      final matchQuery = person.name.toLowerCase().contains(_filterQuery) ||
          person.movieTitle.toLowerCase().contains(_filterQuery) ||
          person.movieCategories
              .any((cat) => cat.toLowerCase().contains(_filterQuery));
      return matchCategory && matchQuery;
    }).toList();

    if (people.isEmpty) {
      return const Center(child: Text('Data karakter tidak ditemukan.'));
    }

    return ListView.builder(
      controller: _charsScrollController,
      padding: const EdgeInsets.all(12),
      itemCount: people.length + (_hasNextPage ? 1 : 0),
      itemBuilder: (context, index) {
        if (index >= people.length) {
          return Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: Center(
              child: _isLoadingMore
                  ? const CircularProgressIndicator(color: Colors.amber)
                  : OutlinedButton.icon(
                      onPressed: _loadMoreData,
                      icon: const Icon(Icons.download),
                      label: const Text('Muat Karakter Lainnya'),
                    ),
            ),
          );
        }

        final person = people[index];
        return Card(
          margin: const EdgeInsets.only(bottom: 10),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                ClipRRect(
                  borderRadius: BorderRadius.circular(10),
                  child: person.image.isNotEmpty
                      ? Image.network(
                          person.image,
                          width: 58,
                          height: 76,
                          fit: BoxFit.cover,
                          errorBuilder: (_, _, _) => _fallbackAvatar(),
                        )
                      : _fallbackAvatar(),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        person.name,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 15,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Film: ${person.movieTitle}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.amberAccent,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        'Gender: ${person.gender} • Peran: ${person.department}',
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.white70,
                        ),
                      ),
                      const SizedBox(height: 8),
                      Wrap(
                        spacing: 6,
                        runSpacing: 4,
                        children: person.movieCategories.map((category) {
                          return Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 3,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.teal.withValues(alpha: 0.2),
                              borderRadius: BorderRadius.circular(8),
                              border: Border.all(
                                color: Colors.tealAccent.withValues(alpha: 0.4),
                              ),
                            ),
                            child: Text(
                              category,
                              style: const TextStyle(
                                fontSize: 11,
                                color: Colors.tealAccent,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          );
                        }).toList(),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _fallbackAvatar() {
    return Container(
      width: 58,
      height: 76,
      color: Colors.teal.withValues(alpha: 0.25),
      child: const Icon(Icons.person, color: Colors.tealAccent, size: 30),
    );
  }
}

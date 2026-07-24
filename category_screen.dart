import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import '../models/anime.dart';
import '../providers/app_provider.dart';
import '../services/anime_service.dart';
import 'anime_detail_screen.dart';

class CategoryScreen extends StatefulWidget {
  const CategoryScreen({super.key});

  @override
  State<CategoryScreen> createState() => _CategoryScreenState();
}

class _CategoryScreenState extends State<CategoryScreen> {
  Map<String, dynamic>? _selectedGenre;
  List<Anime> _results = [];
  bool _loading = false;
  int _page = 1;
  bool _loadingMore = false;
  final ScrollController _scrollCtrl = ScrollController();

  @override
  void initState() {
    super.initState();
    _scrollCtrl.addListener(_onScroll);
  }

  void _onScroll() {
    if (_scrollCtrl.position.pixels >=
            _scrollCtrl.position.maxScrollExtent - 200 &&
        !_loadingMore &&
        _selectedGenre != null) {
      _loadMore();
    }
  }

  Future<void> _selectGenre(Map<String, dynamic> genre) async {
    setState(() {
      _selectedGenre = genre;
      _results = [];
      _page = 1;
      _loading = true;
    });
    final list =
        await AnimeService.getByGenre(genre['id'], page: 1);
    if (mounted) setState(() { _results = list; _loading = false; });
  }

  Future<void> _loadMore() async {
    setState(() => _loadingMore = true);
    _page++;
    final more = await AnimeService.getByGenre(
        _selectedGenre!['id'], page: _page);
    if (mounted) {
      setState(() {
        _results.addAll(more);
        _loadingMore = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().isDark;
    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Text(
          _selectedGenre != null
              ? '${_selectedGenre!['icon']} ${_selectedGenre!['name']}'
              : 'Categorías',
        ),
        leading: _selectedGenre != null
            ? IconButton(
                icon: const Icon(Icons.arrow_back,
                    color: Color(0xFFE63946)),
                onPressed: () =>
                    setState(() { _selectedGenre = null; _results = []; }),
              )
            : null,
      ),
      body: _selectedGenre == null
          ? _buildGenreGrid(isDark, textColor)
          : _buildAnimeList(isDark),
    );
  }

  Widget _buildGenreGrid(bool isDark, Color textColor) {
    final card = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    return GridView.builder(
      padding: const EdgeInsets.all(16),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 1.6,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: AnimeService.genres.length,
      itemBuilder: (_, i) {
        final genre = AnimeService.genres[i];
        return GestureDetector(
          onTap: () => _selectGenre(genre),
          child: Container(
            decoration: BoxDecoration(
              color: card,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                  color: const Color(0xFFE63946).withOpacity(0.3)),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(genre['icon'],
                    style: const TextStyle(fontSize: 32)),
                const SizedBox(height: 6),
                Text(genre['name'],
                    style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.w600,
                        fontSize: 14)),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnimeList(bool isDark) {
    if (_loading) {
      return const Center(
          child: SpinKitFoldingCube(color: Color(0xFFE63946), size: 50));
    }
    if (_results.isEmpty) {
      return const Center(
          child: Text('Sin resultados',
              style: TextStyle(color: Colors.grey)));
    }
    final cardColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    return GridView.builder(
      controller: _scrollCtrl,
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: _results.length + (_loadingMore ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == _results.length) {
          return const Center(
              child:
                  CircularProgressIndicator(color: Color(0xFFE63946)));
        }
        final anime = _results[i];
        return GestureDetector(
          onTap: () => Navigator.push(
              context,
              MaterialPageRoute(
                  builder: (_) => AnimeDetailScreen(anime: anime))),
          child: Container(
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(12),
              boxShadow: const [
                BoxShadow(
                    color: Colors.black26,
                    blurRadius: 6,
                    offset: Offset(0, 2))
              ],
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: ClipRRect(
                    borderRadius: const BorderRadius.vertical(
                        top: Radius.circular(12)),
                    child: CachedNetworkImage(
                      imageUrl: anime.imageUrl,
                      fit: BoxFit.cover,
                      width: double.infinity,
                      placeholder: (_, __) => Container(
                          color: const Color(0xFF1A1A2E),
                          child: const Icon(Icons.image_outlined,
                              color: Colors.grey)),
                      errorWidget: (_, __, ___) => Container(
                          color: const Color(0xFF1A1A2E),
                          child: const Icon(Icons.broken_image_outlined,
                              color: Colors.grey)),
                    ),
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.all(8),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(anime.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                              color: isDark
                                  ? Colors.white
                                  : Colors.black87)),
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.star,
                            color: Colors.amber, size: 12),
                        const SizedBox(width: 3),
                        Text('${anime.score}',
                            style: TextStyle(
                                fontSize: 11,
                                color: Colors.grey.shade500)),
                      ]),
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

  @override
  void dispose() {
    _scrollCtrl.dispose();
    super.dispose();
  }
}

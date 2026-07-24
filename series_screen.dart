import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/tmdb_service.dart';
import 'tmdb_detail_screen.dart';

/// Pantalla principal de Series — SOLO series, sin anime, sin películas
class SeriesScreen extends StatefulWidget {
  const SeriesScreen({super.key});
  @override
  State<SeriesScreen> createState() => _SeriesScreenState();
}

class _SeriesScreenState extends State<SeriesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<TmdbItem> _popular = [];
  List<TmdbItem> _topRated = [];
  List<TmdbItem> _airing = [];
  List<TmdbItem> _onAir = [];
  List<TmdbItem> _searchResults = [];
  List<TmdbItem> _genreResults = [];

  bool _loadingPopular = true;
  bool _loadingTop = true;
  bool _loadingAiring = true;
  bool _loadingOnAir = true;
  bool _searching = false;
  bool _filteringGenre = false;

  int _selectedGenreId = 0;
  int _popularPage = 1;
  bool _loadingMorePopular = false;
  final ScrollController _scrollCtrl = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadAll();
    _scrollCtrl.addListener(_onScroll);
  }

  Future<void> _loadAll() async {
    final results = await Future.wait([
      TmdbService.getPopularSeries(),
      TmdbService.getTopRatedSeries(),
      TmdbService.getAiringToday(),
      TmdbService.getOnTheAir(),
    ]);
    if (mounted) {
      setState(() {
        _popular    = results[0];
        _topRated   = results[1];
        _airing     = results[2];
        _onAir      = results[3];
        _loadingPopular = false;
        _loadingTop     = false;
        _loadingAiring  = false;
        _loadingOnAir   = false;
      });
    }
  }

  void _onScroll() {
    if (_tabController.index == 0 &&
        _scrollCtrl.position.pixels >=
            _scrollCtrl.position.maxScrollExtent - 200 &&
        !_loadingMorePopular) {
      _loadMorePopular();
    }
  }

  Future<void> _loadMorePopular() async {
    setState(() => _loadingMorePopular = true);
    _popularPage++;
    final more = await TmdbService.getPopularSeries(page: _popularPage);
    if (mounted) {
      setState(() {
        _popular.addAll(more);
        _loadingMorePopular = false;
      });
    }
  }

  Future<void> _search(String q) async {
    if (q.isEmpty) return;
    setState(() => _searching = true);
    final r = await TmdbService.searchSeries(q);
    if (mounted) setState(() { _searchResults = r; _searching = false; });
  }

  Future<void> _filterByGenre(int id) async {
    setState(() { _selectedGenreId = id; _filteringGenre = true; });
    final r = await TmdbService.getSeriesByGenre(id);
    if (mounted) setState(() { _genreResults = r; _filteringGenre = false; });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().isDark;
    final bg     = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF0D0D0D) : Colors.white,
        title: Row(children: [
          const Icon(Icons.live_tv_rounded, color: Color(0xFFE63946)),
          const SizedBox(width: 8),
          Text('Series', style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold)),
        ]),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFFE63946),
          labelColor: const Color(0xFFE63946),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: '🔥 Populares'),
            Tab(text: '⭐ Mejor Valoradas'),
            Tab(text: '📡 En Emisión Hoy'),
            Tab(text: '📺 En Antena'),
            Tab(text: '🔍 Explorar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGrid(_popular, _loadingPopular, scrollCtrl: _scrollCtrl,
              loadingMore: _loadingMorePopular),
          _buildGrid(_topRated, _loadingTop),
          _buildGrid(_airing, _loadingAiring),
          _buildGrid(_onAir, _loadingOnAir),
          _buildExploreTab(isDark),
        ],
      ),
    );
  }

  Widget _buildExploreTab(bool isDark) {
    return Column(children: [
      // Barra búsqueda
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: _searchCtrl,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Buscar serie...',
            hintStyle: const TextStyle(color: Colors.grey),
            prefixIcon: const Icon(Icons.search, color: Color(0xFFE63946)),
            suffixIcon: IconButton(
              icon: const Icon(Icons.send, color: Color(0xFFE63946)),
              onPressed: () => _search(_searchCtrl.text),
            ),
            filled: true,
            fillColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
          ),
          onSubmitted: _search,
        ),
      ),
      // Géneros chips
      SizedBox(
        height: 44,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: TmdbService.tvGenres.length,
          itemBuilder: (_, i) {
            final g = TmdbService.tvGenres[i];
            final selected = _selectedGenreId == g['id'];
            return Padding(
              padding: const EdgeInsets.only(right: 8),
              child: FilterChip(
                label: Text('${g['icon']} ${g['name']}',
                    style: const TextStyle(fontSize: 12)),
                selected: selected,
                selectedColor: const Color(0xFFE63946),
                backgroundColor:
                    isDark ? const Color(0xFF1A1A2E) : Colors.grey.shade200,
                labelStyle:
                    TextStyle(color: selected ? Colors.white : Colors.grey),
                onSelected: (_) => _filterByGenre(g['id']),
              ),
            );
          },
        ),
      ),
      const SizedBox(height: 8),
      // Resultados
      Expanded(
        child: _searching || _filteringGenre
            ? const Center(
                child: SpinKitFoldingCube(
                    color: Color(0xFFE63946), size: 50))
            : _searchCtrl.text.isNotEmpty
                ? _buildGrid(_searchResults, false)
                : _selectedGenreId != 0
                    ? _buildGrid(_genreResults, false)
                    : const Center(
                        child: Text('Busca o filtra por género',
                            style: TextStyle(color: Colors.grey))),
      ),
    ]);
  }

  Widget _buildGrid(List<TmdbItem> list, bool loading,
      {ScrollController? scrollCtrl, bool loadingMore = false}) {
    if (loading) {
      return const Center(
          child: SpinKitFoldingCube(color: Color(0xFFE63946), size: 50));
    }
    if (list.isEmpty) {
      return const Center(
          child: Text('Sin resultados', style: TextStyle(color: Colors.grey)));
    }
    return GridView.builder(
      controller: scrollCtrl,
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: list.length + (loadingMore ? 1 : 0),
      itemBuilder: (_, i) {
        if (i == list.length) {
          return const Center(
              child: CircularProgressIndicator(color: Color(0xFFE63946)));
        }
        return _card(list[i]);
      },
    );
  }

  Widget _card(TmdbItem item) {
    final isDark = context.read<AppProvider>().isDark;
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => TmdbDetailScreen(item: item))),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
          borderRadius: BorderRadius.circular(12),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: item.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: item.imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (_, __) => _imgPlaceholder(),
                        errorWidget: (_, __, ___) => _imgPlaceholder(),
                      )
                    : _imgPlaceholder(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.star, color: Colors.amber, size: 12),
                    const SizedBox(width: 3),
                    Text(item.rating.toStringAsFixed(1),
                        style: const TextStyle(
                            fontSize: 11, color: Colors.grey)),
                    if (item.year.isNotEmpty) ...[
                      const SizedBox(width: 6),
                      Text(item.year,
                          style: const TextStyle(
                              fontSize: 11, color: Colors.grey)),
                    ],
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
      color: const Color(0xFF1A1A2E),
      child: const Center(
          child: Icon(Icons.live_tv_outlined, color: Colors.grey, size: 40)));

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }
}

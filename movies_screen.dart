import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/tmdb_service.dart';
import 'tmdb_detail_screen.dart';

/// Pantalla principal de Películas — SOLO películas, todas las que han existido
class MoviesScreen extends StatefulWidget {
  const MoviesScreen({super.key});
  @override
  State<MoviesScreen> createState() => _MoviesScreenState();
}

class _MoviesScreenState extends State<MoviesScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<TmdbItem> _popular = [];
  List<TmdbItem> _topRated = [];
  List<TmdbItem> _nowPlaying = [];
  List<TmdbItem> _upcoming = [];
  List<TmdbItem> _searchResults = [];
  List<TmdbItem> _genreResults = [];

  bool _loadingPopular  = true;
  bool _loadingTop      = true;
  bool _loadingNow      = true;
  bool _loadingUpcoming = true;
  bool _searching       = false;
  bool _filteringGenre  = false;

  int _selectedGenreId   = 0;
  int _popularPage       = 1;
  bool _loadingMore      = false;
  final ScrollController _scrollCtrl  = ScrollController();
  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadAll();
    _scrollCtrl.addListener(_onScroll);
  }

  Future<void> _loadAll() async {
    final r = await Future.wait([
      TmdbService.getPopularMovies(),
      TmdbService.getTopRatedMovies(),
      TmdbService.getNowPlayingMovies(),
      TmdbService.getUpcomingMovies(),
    ]);
    if (mounted) setState(() {
      _popular     = r[0];
      _topRated    = r[1];
      _nowPlaying  = r[2];
      _upcoming    = r[3];
      _loadingPopular  = false;
      _loadingTop      = false;
      _loadingNow      = false;
      _loadingUpcoming = false;
    });
  }

  void _onScroll() {
    if (_tabController.index == 0 &&
        _scrollCtrl.position.pixels >=
            _scrollCtrl.position.maxScrollExtent - 200 &&
        !_loadingMore) {
      _loadMorePopular();
    }
  }

  Future<void> _loadMorePopular() async {
    setState(() => _loadingMore = true);
    _popularPage++;
    final more = await TmdbService.getPopularMovies(page: _popularPage);
    if (mounted) setState(() { _popular.addAll(more); _loadingMore = false; });
  }

  Future<void> _search(String q) async {
    if (q.isEmpty) return;
    setState(() => _searching = true);
    final r = await TmdbService.searchMovies(q);
    if (mounted) setState(() { _searchResults = r; _searching = false; });
  }

  Future<void> _filterByGenre(int id) async {
    setState(() { _selectedGenreId = id; _filteringGenre = true; });
    final r = await TmdbService.getMoviesByGenre(id);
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
          const Icon(Icons.movie_rounded, color: Color(0xFFE63946)),
          const SizedBox(width: 8),
          Text('Películas', style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold)),
        ]),
        actions: [
          // ─── CAST TO TV ───
          IconButton(
            icon: const Icon(Icons.cast_rounded, color: Color(0xFFE63946)),
            tooltip: 'Compartir pantalla al TV',
            onPressed: () => _showCastDialog(context),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFFE63946),
          labelColor: const Color(0xFFE63946),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: '🔥 Populares'),
            Tab(text: '⭐ Mejor Valoradas'),
            Tab(text: '🎬 En Cines'),
            Tab(text: '🗓️ Próximamente'),
            Tab(text: '🔍 Explorar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGrid(_popular, _loadingPopular,
              scrollCtrl: _scrollCtrl, loadingMore: _loadingMore),
          _buildGrid(_topRated, _loadingTop),
          _buildGrid(_nowPlaying, _loadingNow),
          _buildGrid(_upcoming, _loadingUpcoming),
          _buildExploreTab(isDark),
        ],
      ),
    );
  }

  // ─────────────────────────────────────────────────────────────
  // CAST TO TV
  // ─────────────────────────────────────────────────────────────
  void _showCastDialog(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor:
          context.read<AppProvider>().isDark
              ? const Color(0xFF1A1A2E)
              : Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(20))),
      builder: (_) => Padding(
        padding: const EdgeInsets.all(24),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(Icons.cast_connected_rounded,
                color: Color(0xFFE63946), size: 48),
            const SizedBox(height: 12),
            const Text(
              'Compartir pantalla al TV',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),
            const Text(
              'Asegúrate de que tu celular y tu TV estén conectados a la misma red Wi-Fi.',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 13),
            ),
            const SizedBox(height: 20),
            _castOption(Icons.screen_share_rounded, 'Google Cast / Chromecast',
                'Para Smart TV con Chromecast', () {
              Navigator.pop(context);
              _startCast('chromecast');
            }),
            const SizedBox(height: 10),
            _castOption(Icons.airplay_rounded, 'AirPlay (Apple TV)',
                'Para iPhone, iPad y Apple TV', () {
              Navigator.pop(context);
              _startCast('airplay');
            }),
            const SizedBox(height: 10),
            _castOption(Icons.smart_screen_rounded, 'DLNA / Smart TV',
                'Para Samsung, LG, Sony, etc.', () {
              Navigator.pop(context);
              _startCast('dlna');
            }),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Widget _castOption(
      IconData icon, String title, String subtitle, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFE63946)),
      title: Text(title, style: const TextStyle(fontWeight: FontWeight.w600)),
      subtitle: Text(subtitle, style: const TextStyle(color: Colors.grey, fontSize: 12)),
      onTap: onTap,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: const Color(0xFFE63946).withOpacity(0.08),
    );
  }

  void _startCast(String type) {
    // En producción: integrar cast_framework (Android) / AVFoundation (iOS)
    // Por ahora mostramos instrucciones nativas según tipo
    String msg = '';
    switch (type) {
      case 'chromecast':
        msg = 'En Android: desliza desde arriba → "Compartir pantalla" → '
            'selecciona tu Chromecast.\n\n'
            'En iOS: Centro de control → Duplicar pantalla → Selecciona tu Chromecast.';
        break;
      case 'airplay':
        msg = 'En iPhone/iPad: Centro de control → Duplicar pantalla → '
            'Selecciona tu Apple TV.';
        break;
      case 'dlna':
        msg = 'En Android: Configuración → Conexiones → Transmisión → '
            'Selecciona tu Smart TV.\n\n'
            'En iOS: Centro de control → Duplicar pantalla → Selecciona tu TV.';
        break;
    }
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.read<AppProvider>().isDark
            ? const Color(0xFF1A1A2E)
            : Colors.white,
        title: const Row(children: [
          Icon(Icons.cast_rounded, color: Color(0xFFE63946)),
          SizedBox(width: 8),
          Text('Cómo conectar'),
        ]),
        content: Text(msg,
            style: const TextStyle(fontSize: 13, height: 1.6)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido',
                style: TextStyle(color: Color(0xFFE63946))),
          )
        ],
      ),
    );
  }

  Widget _buildExploreTab(bool isDark) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: _searchCtrl,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Buscar película...',
            hintStyle: const TextStyle(color: Colors.grey),
            prefixIcon:
                const Icon(Icons.search, color: Color(0xFFE63946)),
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
      SizedBox(
        height: 44,
        child: ListView.builder(
          scrollDirection: Axis.horizontal,
          padding: const EdgeInsets.symmetric(horizontal: 12),
          itemCount: TmdbService.movieGenres.length,
          itemBuilder: (_, i) {
            final g = TmdbService.movieGenres[i];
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
            BoxShadow(
                color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))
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
          child: Icon(Icons.movie_outlined, color: Colors.grey, size: 40)));

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    _scrollCtrl.dispose();
    super.dispose();
  }
}

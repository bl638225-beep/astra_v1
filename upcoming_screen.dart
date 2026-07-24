import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import '../models/upcoming.dart';
import '../models/anime.dart';
import '../providers/app_provider.dart';
import '../services/anime_service.dart';
import '../services/tmdb_service.dart';
import '../widgets/upcoming_banner.dart';
import 'anime_detail_screen.dart';
import 'tmdb_detail_screen.dart';

/// Pantalla dedicada: lista todos los próximos estrenos y temporadas
class UpcomingScreen extends StatefulWidget {
  const UpcomingScreen({super.key});
  @override
  State<UpcomingScreen> createState() => _UpcomingScreenState();
}

class _UpcomingScreenState extends State<UpcomingScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<Anime>  _upcomingAnime = [];
  List<UpcomingRelease> _upcomingTv = [];
  List<TmdbItem> _upcomingMovies = [];

  bool _loadingAnime   = true;
  bool _loadingTv      = true;
  bool _loadingMovies  = true;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 3, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    // Cargar las 3 secciones en paralelo
    await Future.wait([
      _fetchAnime(),
      _fetchTv(),
      _fetchMovies(),
    ]);
  }

  Future<void> _fetchAnime() async {
    final list = await AnimeService.getUpcomingAnime();
    if (mounted) setState(() { _upcomingAnime = list; _loadingAnime = false; });
  }

  Future<void> _fetchTv() async {
    final list = await TmdbService.getUpcomingTvList();
    if (mounted) setState(() { _upcomingTv = list; _loadingTv = false; });
  }

  Future<void> _fetchMovies() async {
    final list = await TmdbService.getUpcomingMovies();
    if (mounted) setState(() { _upcomingMovies = list; _loadingMovies = false; });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().isDark;
    final bg     = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF0D0D0D) : Colors.white,
        title: const Row(children: [
          Text('🗓️ ', style: TextStyle(fontSize: 20)),
          Text('Próximos Estrenos',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ]),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFE63946),
          labelColor: const Color(0xFFE63946),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: '🎌 Anime'),
            Tab(text: '📺 Series'),
            Tab(text: '🎬 Películas'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _animeTab(isDark),
          _tvTab(isDark),
          _moviesTab(isDark),
        ],
      ),
    );
  }

  // ─── Tab Anime ────────────────────────────────────────────────────────────
  Widget _animeTab(bool isDark) {
    if (_loadingAnime) {
      return const Center(
          child: SpinKitFoldingCube(color: Color(0xFFE63946), size: 50));
    }
    if (_upcomingAnime.isEmpty) {
      return _emptyState('No hay estrenos de anime próximos');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _upcomingAnime.length,
      itemBuilder: (_, i) {
        final anime = _upcomingAnime[i];
        return _AnimeUpcomingCard(anime: anime, isDark: isDark);
      },
    );
  }

  // ─── Tab Series ────────────────────────────────────────────────────────────
  Widget _tvTab(bool isDark) {
    if (_loadingTv) {
      return const Center(
          child: SpinKitFoldingCube(color: Color(0xFFE63946), size: 50));
    }
    if (_upcomingTv.isEmpty) {
      return _emptyState('No hay próximas temporadas detectadas');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _upcomingTv.length,
      itemBuilder: (_, i) => Padding(
        padding: const EdgeInsets.only(bottom: 12),
        child: UpcomingBanner(upcoming: _upcomingTv[i]),
      ),
    );
  }

  // ─── Tab Películas ─────────────────────────────────────────────────────────
  Widget _moviesTab(bool isDark) {
    if (_loadingMovies) {
      return const Center(
          child: SpinKitFoldingCube(color: Color(0xFFE63946), size: 50));
    }
    if (_upcomingMovies.isEmpty) {
      return _emptyState('No hay próximos estrenos de películas');
    }
    return ListView.builder(
      padding: const EdgeInsets.all(16),
      itemCount: _upcomingMovies.length,
      itemBuilder: (_, i) {
        final m = _upcomingMovies[i];
        return _MovieUpcomingCard(item: m, isDark: isDark);
      },
    );
  }

  Widget _emptyState(String msg) => Center(
        child: Column(mainAxisAlignment: MainAxisAlignment.center, children: [
          const Text('🗓️', style: TextStyle(fontSize: 48)),
          const SizedBox(height: 12),
          Text(msg, style: const TextStyle(color: Colors.grey, fontSize: 15)),
        ]),
      );

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

// ─── Card de anime próximo ─────────────────────────────────────────────────
class _AnimeUpcomingCard extends StatelessWidget {
  final Anime anime;
  final bool isDark;
  const _AnimeUpcomingCard({required this.anime, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final releaseDate = anime.airedFrom;
    final now         = DateTime.now();
    final isAvailable = releaseDate != null && now.isAfter(releaseDate);
    final isFuture    = releaseDate != null && releaseDate.isAfter(now);

    // Si ya está disponible hace más de 3 meses, no mostrar en próximos
    if (isAvailable &&
        releaseDate != null &&
        now.difference(releaseDate).inDays > 90) return const SizedBox.shrink();

    final cardColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;

    const months = [
      '', 'ene', 'feb', 'mar', 'abr', 'may', 'jun',
      'jul', 'ago', 'sep', 'oct', 'nov', 'dic'
    ];
    String dateStr = 'Fecha por confirmar';
    String daysStr = '';
    if (releaseDate != null) {
      dateStr = '${releaseDate.day} ${months[releaseDate.month]} ${releaseDate.year}';
      final diff = releaseDate.difference(now);
      if (isAvailable)       daysStr = '✅ Disponible';
      else if (diff.inDays == 0) daysStr = '¡Hoy!';
      else if (diff.inDays == 1) daysStr = 'Mañana';
      else                   daysStr = 'En ${diff.inDays} días';
    }

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(
            builder: (_) => AnimeDetailScreen(anime: anime)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            // Poster
            ClipRRect(
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(16)),
              child: CachedNetworkImage(
                imageUrl: anime.imageUrl,
                width: 80,
                height: 115,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  width: 80,
                  height: 115,
                  color: const Color(0xFF1A1A2E),
                  child: const Icon(Icons.image_not_supported,
                      color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 12),
            // Info
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Badge de estado
                    Container(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: isAvailable
                            ? Colors.green.withOpacity(0.15)
                            : isFuture
                                ? const Color(0xFFE63946).withOpacity(0.12)
                                : Colors.orange.withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Text(
                        isAvailable
                            ? '✅ Ya disponible'
                            : isFuture
                                ? '🔜 Próximo estreno'
                                : '📅 Por confirmar',
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: FontWeight.bold,
                          color: isAvailable
                              ? Colors.green
                              : isFuture
                                  ? const Color(0xFFE63946)
                                  : Colors.orange,
                        ),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      anime.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    // Tipo y episodios
                    Text(
                      '${anime.type}  •  ${anime.episodes > 0 ? '${anime.episodes} eps' : 'Eps TBD'}',
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 11),
                    ),
                    const SizedBox(height: 6),
                    // Fecha
                    Row(children: [
                      const Icon(Icons.calendar_today_rounded,
                          size: 13, color: Color(0xFFE63946)),
                      const SizedBox(width: 4),
                      Text(
                        dateStr,
                        style: const TextStyle(
                            fontSize: 12,
                            color: Color(0xFFE63946),
                            fontWeight: FontWeight.w600),
                      ),
                    ]),
                    if (daysStr.isNotEmpty) ...[
                      const SizedBox(height: 2),
                      Text(daysStr,
                          style: TextStyle(
                              fontSize: 11,
                              color: isAvailable
                                  ? Colors.green
                                  : Colors.grey)),
                    ],
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right_rounded,
                  color: Colors.grey, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

// ─── Card de película próxima ──────────────────────────────────────────────
class _MovieUpcomingCard extends StatelessWidget {
  final TmdbItem item;
  final bool isDark;
  const _MovieUpcomingCard({required this.item, required this.isDark});

  @override
  Widget build(BuildContext context) {
    final cardColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;

    return GestureDetector(
      onTap: () => Navigator.push(
        context,
        MaterialPageRoute(builder: (_) => TmdbDetailScreen(item: item)),
      ),
      child: Container(
        margin: const EdgeInsets.only(bottom: 14),
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(16),
          boxShadow: [
            BoxShadow(
                color: Colors.black.withOpacity(0.08),
                blurRadius: 8,
                offset: const Offset(0, 2)),
          ],
        ),
        child: Row(
          children: [
            ClipRRect(
              borderRadius:
                  const BorderRadius.horizontal(left: Radius.circular(16)),
              child: CachedNetworkImage(
                imageUrl: item.imageUrl,
                width: 80,
                height: 115,
                fit: BoxFit.cover,
                errorWidget: (_, __, ___) => Container(
                  width: 80,
                  height: 115,
                  color: const Color(0xFF1A1A2E),
                  child: const Icon(Icons.movie_outlined,
                      color: Colors.grey),
                ),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Padding(
                padding: const EdgeInsets.symmetric(
                    vertical: 12, horizontal: 4),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 8, vertical: 3),
                      decoration: BoxDecoration(
                        color: const Color(0xFFE63946).withOpacity(0.12),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: const Text(
                        '🎬 Próximo estreno',
                        style: TextStyle(
                            fontSize: 10,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFFE63946)),
                      ),
                    ),
                    const SizedBox(height: 6),
                    Text(
                      item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 14,
                          color: isDark ? Colors.white : Colors.black87),
                    ),
                    const SizedBox(height: 4),
                    if (item.year.isNotEmpty)
                      Row(children: [
                        const Icon(Icons.calendar_today_rounded,
                            size: 13, color: Color(0xFFE63946)),
                        const SizedBox(width: 4),
                        Text(
                          item.year,
                          style: const TextStyle(
                              fontSize: 12,
                              color: Color(0xFFE63946),
                              fontWeight: FontWeight.w600),
                        ),
                      ]),
                    if (item.rating > 0) ...[
                      const SizedBox(height: 4),
                      Row(children: [
                        const Icon(Icons.star, color: Colors.amber, size: 13),
                        const SizedBox(width: 3),
                        Text(item.rating.toStringAsFixed(1),
                            style: const TextStyle(
                                fontSize: 11, color: Colors.grey)),
                      ]),
                    ],
                  ],
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.only(right: 12),
              child: Icon(Icons.chevron_right_rounded,
                  color: Colors.grey, size: 20),
            ),
          ],
        ),
      ),
    );
  }
}

import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import '../models/upcoming.dart';
import '../providers/app_provider.dart';
import '../services/tmdb_service.dart';
import '../widgets/upcoming_banner.dart';
import 'player_screen.dart';

/// Pantalla de detalle para Series, Películas y Kids (TMDB)
class TmdbDetailScreen extends StatefulWidget {
  final TmdbItem item;
  const TmdbDetailScreen({super.key, required this.item});

  @override
  State<TmdbDetailScreen> createState() => _TmdbDetailScreenState();
}

class _TmdbDetailScreenState extends State<TmdbDetailScreen> {
  TmdbDetail? _detail;
  bool _loading = true;
  int _selectedSeason = 1;
  List<Map<String, dynamic>> _episodes = [];
  bool _loadingEpisodes = false;
  bool _spoilerMode = false;
  UpcomingRelease? _upcoming;
  bool _loadingUpcoming = false;

  @override
  void initState() {
    super.initState();
    _loadDetail();
  }

  Future<void> _loadDetail() async {
    final d = await TmdbService.getDetail(
        widget.item.id, widget.item.mediaType);
    if (mounted) {
      setState(() {
        _detail  = d;
        _loading = false;
        _spoilerMode = context.read<AppProvider>().spoilerMode;
      });
      if (d != null && widget.item.mediaType == 'tv' && d.seasons.isNotEmpty) {
        final firstRealSeason = d.seasons.firstWhere(
          (s) => (s['number'] as int) > 0,
          orElse: () => d.seasons.first,
        );
        _selectedSeason = firstRealSeason['number'] as int;
        _loadEpisodes(_selectedSeason);
      }
      // Cargar próximo estreno/temporada en paralelo
      _loadUpcoming();
    }
  }

  Future<void> _loadUpcoming() async {
    setState(() => _loadingUpcoming = true);
    final up = await TmdbService.getTvUpcoming(widget.item);
    if (mounted) setState(() { _upcoming = up; _loadingUpcoming = false; });
  }

  Future<void> _loadEpisodes(int season) async {
    setState(() => _loadingEpisodes = true);
    final eps = await TmdbService.getSeasonEpisodes(widget.item.id, season);
    if (mounted) setState(() { _episodes = eps; _loadingEpisodes = false; });
  }

  @override
  Widget build(BuildContext context) {
    final isDark  = context.watch<AppProvider>().isDark;
    final bg      = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);
    final item    = widget.item;

    return Scaffold(
      backgroundColor: bg,
      body: _loading
          ? const Center(
              child: SpinKitFoldingCube(color: Color(0xFFE63946), size: 50))
          : CustomScrollView(
              slivers: [
                // ── Hero image ──────────────────────────────────────────
                SliverAppBar(
                  expandedHeight: 280,
                  pinned: true,
                  backgroundColor: const Color(0xFF0D0D0D),
                  actions: [
                    // Cast to TV
                    IconButton(
                      icon: const Icon(Icons.cast_rounded,
                          color: Colors.white),
                      tooltip: 'Compartir al TV',
                      onPressed: () => _showCastSheet(context),
                    ),
                  ],
                  flexibleSpace: FlexibleSpaceBar(
                    background: Stack(
                      fit: StackFit.expand,
                      children: [
                        if (item.backdropUrl.isNotEmpty)
                          CachedNetworkImage(
                            imageUrl: item.backdropUrl,
                            fit: BoxFit.cover,
                            placeholder: (_, __) => const ColoredBox(
                                color: Color(0xFF1A1A2E)),
                            errorWidget: (_, __, ___) => const ColoredBox(
                                color: Color(0xFF1A1A2E)),
                          )
                        else
                          const ColoredBox(color: Color(0xFF1A1A2E)),
                        Container(
                          decoration: BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Colors.black.withOpacity(0.9),
                              ],
                            ),
                          ),
                        ),
                        Positioned(
                          bottom: 16,
                          left: 16,
                          right: 16,
                          child: Row(
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(10),
                                child: CachedNetworkImage(
                                  imageUrl: item.imageUrl,
                                  width: 80,
                                  height: 120,
                                  fit: BoxFit.cover,
                                  placeholder: (_, __) => Container(
                                      width: 80,
                                      height: 120,
                                      color: const Color(0xFF1A1A2E)),
                                  errorWidget: (_, __, ___) => Container(
                                      width: 80,
                                      height: 120,
                                      color: const Color(0xFF1A1A2E),
                                      child: const Icon(Icons.image_not_supported,
                                          color: Colors.grey)),
                                ),
                              ),
                              const SizedBox(width: 12),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(item.title,
                                        style: const TextStyle(
                                            color: Colors.white,
                                            fontSize: 18,
                                            fontWeight: FontWeight.bold)),
                                    const SizedBox(height: 6),
                                    Row(children: [
                                      const Icon(Icons.star,
                                          color: Colors.amber, size: 14),
                                      const SizedBox(width: 4),
                                      Text(item.rating.toStringAsFixed(1),
                                          style: const TextStyle(
                                              color: Colors.white70,
                                              fontSize: 13)),
                                      const SizedBox(width: 10),
                                      if (item.year.isNotEmpty)
                                        Text(item.year,
                                            style: const TextStyle(
                                                color: Colors.white54,
                                                fontSize: 12)),
                                    ]),
                                    const SizedBox(height: 6),
                                    Row(children: [
                                      _badge(
                                          item.mediaType == 'movie'
                                              ? '🎬 Película'
                                              : '📺 Serie',
                                          const Color(0xFFE63946)),
                                      if (_detail?.status != null) ...[
                                        const SizedBox(width: 6),
                                        _badge(_detail!.status!,
                                            Colors.green),
                                      ],
                                    ]),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // ── Botones de acción ────────────────────────────────────
                SliverToBoxAdapter(
                  child: Padding(
                    padding: const EdgeInsets.all(16),
                    child: Row(children: [
                      // Reproducir (solo películas; series → primer episodio)
                      Expanded(
                        child: ElevatedButton.icon(
                          style: ElevatedButton.styleFrom(
                            backgroundColor: const Color(0xFFE63946),
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                                borderRadius: BorderRadius.circular(12)),
                            padding: const EdgeInsets.symmetric(vertical: 12),
                          ),
                          icon: const Icon(Icons.play_arrow_rounded),
                          label: Text(
                            item.mediaType == 'movie'
                                ? 'Ver Película'
                                : 'Ver Episodio 1',
                            style: const TextStyle(
                                fontWeight: FontWeight.bold)),
                          onPressed: () => _playContent(),
                        ),
                      ),
                      const SizedBox(width: 10),
                      // Cast to TV
                      OutlinedButton.icon(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE63946)),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                          padding: const EdgeInsets.symmetric(
                              vertical: 12, horizontal: 14),
                        ),
                        icon: const Icon(Icons.cast_rounded,
                            color: Color(0xFFE63946)),
                        label: const Text('TV',
                            style: TextStyle(color: Color(0xFFE63946))),
                        onPressed: () => _showCastSheet(context),
                      ),
                    ]),
                  ),
                ),

                // ── 🗓️ PRÓXIMA TEMPORADA / ESTRENO ──────────────────────
                SliverToBoxAdapter(
                  child: _loadingUpcoming
                      ? const SizedBox.shrink()
                      : (_upcoming != null
                          ? Padding(
                              padding:
                                  const EdgeInsets.fromLTRB(16, 4, 16, 0),
                              child: UpcomingBanner(upcoming: _upcoming!),
                            )
                          : const SizedBox.shrink()),
                ),

                // ── Sinopsis ──────────────────────────────────────────────
                if (item.overview.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding:
                          const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Sinopsis',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 6),
                          _spoilerMode
                              ? GestureDetector(
                                  onTap: () =>
                                      setState(() => _spoilerMode = false),
                                  child: Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: Colors.grey.withOpacity(0.2),
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: const Row(
                                        mainAxisAlignment:
                                            MainAxisAlignment.center,
                                        children: [
                                          Icon(Icons.visibility_off,
                                              color: Colors.grey),
                                          SizedBox(width: 8),
                                          Text('Toca para ver sinopsis',
                                              style: TextStyle(
                                                  color: Colors.grey)),
                                        ]),
                                  ),
                                )
                              : Text(item.overview,
                                  style: TextStyle(
                                      color: isDark
                                          ? Colors.white70
                                          : Colors.black87,
                                      height: 1.5)),
                        ],
                      ),
                    ),
                  ),

                // ── Reparto ───────────────────────────────────────────────
                if (_detail != null && _detail!.cast.isNotEmpty)
                  SliverToBoxAdapter(
                    child: Padding(
                      padding: const EdgeInsets.fromLTRB(16, 16, 16, 4),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text('Reparto',
                              style: TextStyle(
                                  fontSize: 16, fontWeight: FontWeight.bold)),
                          const SizedBox(height: 8),
                          Wrap(
                            spacing: 8,
                            runSpacing: 6,
                            children: _detail!.cast
                                .map((c) => Chip(
                                      label: Text(c,
                                          style: const TextStyle(fontSize: 11)),
                                      backgroundColor: isDark
                                          ? const Color(0xFF1A1A2E)
                                          : Colors.grey.shade200,
                                    ))
                                .toList(),
                          ),
                        ],
                      ),
                    ),
                  ),

                // ── Temporadas + Episodios (solo TV) ──────────────────────
                if (widget.item.mediaType == 'tv' &&
                    _detail != null &&
                    _detail!.seasons.isNotEmpty)
                  ..._buildSeasonsSection(isDark),

                // ── Similares ─────────────────────────────────────────────
                if (_detail != null && _detail!.similar.isNotEmpty)
                  ..._buildSimilarSection(isDark),

                const SliverToBoxAdapter(child: SizedBox(height: 30)),
              ],
            ),
    );
  }

  // ─── Temporadas ──────────────────────────────────────────────────────────
  List<Widget> _buildSeasonsSection(bool isDark) {
    final realSeasons = _detail!.seasons
        .where((s) => (s['number'] as int) > 0)
        .toList();

    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(children: [
                const Text('Temporadas',
                    style: TextStyle(
                        fontSize: 16, fontWeight: FontWeight.bold)),
                const Spacer(),
                Text(
                    '${_detail!.numberOfSeasons ?? realSeasons.length} temp · '
                    '${_detail!.numberOfEpisodes ?? '?'} eps',
                    style: const TextStyle(color: Colors.grey, fontSize: 12)),
              ]),
              const SizedBox(height: 10),
              SizedBox(
                height: 40,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  itemCount: realSeasons.length,
                  itemBuilder: (_, i) {
                    final s = realSeasons[i];
                    final sNum = s['number'] as int;
                    final sel  = sNum == _selectedSeason;
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: GestureDetector(
                        onTap: () {
                          setState(() => _selectedSeason = sNum);
                          _loadEpisodes(sNum);
                        },
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 16, vertical: 8),
                          decoration: BoxDecoration(
                            color: sel
                                ? const Color(0xFFE63946)
                                : (isDark
                                    ? const Color(0xFF1A1A2E)
                                    : Colors.grey.shade200),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text('T$sNum',
                              style: TextStyle(
                                  color:
                                      sel ? Colors.white : Colors.grey,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      SliverToBoxAdapter(
        child: _loadingEpisodes
            ? const Padding(
                padding: EdgeInsets.all(20),
                child: Center(
                    child: SpinKitFoldingCube(
                        color: Color(0xFFE63946), size: 40)))
            : ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                padding:
                    const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
                itemCount: _episodes.length,
                itemBuilder: (_, i) {
                  final ep = _episodes[i];
                  final title = _spoilerMode
                      ? 'Episodio ${ep['number']}'
                      : '${ep['number']}. ${ep['name']}';
                  return Card(
                    margin: const EdgeInsets.only(bottom: 8),
                    color: isDark
                        ? const Color(0xFF1A1A2E)
                        : Colors.white,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                    child: ListTile(
                      contentPadding: const EdgeInsets.symmetric(
                          horizontal: 12, vertical: 6),
                      leading: ep['stillPath'].isNotEmpty
                          ? ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: ep['stillPath'],
                                width: 80,
                                height: 50,
                                fit: BoxFit.cover,
                                placeholder: (_, __) =>
                                    _episodeThumbPlaceholder(),
                                errorWidget: (_, __, ___) =>
                                    _episodeThumbPlaceholder(),
                              ),
                            )
                          : _episodeThumbPlaceholder(),
                      title: Text(title,
                          style: TextStyle(
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                              color: isDark ? Colors.white : Colors.black87)),
                      subtitle: ep['runtime'] != null && ep['runtime'] > 0
                          ? Text('${ep['runtime']} min',
                              style: const TextStyle(
                                  color: Colors.grey, fontSize: 11))
                          : null,
                      trailing: IconButton(
                        icon: const Icon(Icons.play_circle_fill_rounded,
                            color: Color(0xFFE63946), size: 32),
                        onPressed: () => _playEpisodeId(ep),
                      ),
                    ),
                  );
                },
              ),
      ),
    ];
  }

  // ─── Similares ────────────────────────────────────────────────────────────
  List<Widget> _buildSimilarSection(bool isDark) {
    return [
      SliverToBoxAdapter(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
          child: const Text('Contenido similar',
              style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold)),
        ),
      ),
      SliverToBoxAdapter(
        child: SizedBox(
          height: 200,
          child: ListView.builder(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: _detail!.similar.length,
            itemBuilder: (_, i) {
              final s = _detail!.similar[i];
              return GestureDetector(
                onTap: () => Navigator.push(context,
                    MaterialPageRoute(
                        builder: (_) => TmdbDetailScreen(item: s))),
                child: Container(
                  width: 110,
                  margin: const EdgeInsets.only(right: 10),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(10),
                          child: s.imageUrl.isNotEmpty
                              ? CachedNetworkImage(
                                  imageUrl: s.imageUrl,
                                  fit: BoxFit.cover,
                                  width: 110,
                                  placeholder: (_, __) =>
                                      const ColoredBox(
                                          color: Color(0xFF1A1A2E)),
                                  errorWidget: (_, __, ___) =>
                                      const ColoredBox(
                                          color: Color(0xFF1A1A2E)),
                                )
                              : const ColoredBox(
                                  color: Color(0xFF1A1A2E)),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(s.title,
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(fontSize: 11)),
                    ],
                  ),
                ),
              );
            },
          ),
        ),
      ),
    ];
  }

  // ─── Helpers ──────────────────────────────────────────────────────────────
  void _playContent() {
    // Para TMDB usamos el ID como episodeId (el service buscará el stream)
    final episodeId = '${widget.item.mediaType}-${widget.item.id}-1';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          episodeId: episodeId,
          episodeTitle: widget.item.title,
          language: 'sub-es',
          malId: widget.item.id,
        ),
      ),
    );
  }

  void _playEpisodeId(Map<String, dynamic> ep) {
    final episodeId =
        'tv-${widget.item.id}-s${_selectedSeason}e${ep['number']}';
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          episodeId: episodeId,
          episodeTitle:
              '${widget.item.title} - T$_selectedSeason E${ep['number']}: ${ep['name']}',
          language: 'sub-es',
          malId: widget.item.id,
        ),
      ),
    );
  }

  // ─── Cast to TV (Bottom Sheet) ────────────────────────────────────────────
  void _showCastSheet(BuildContext context) {
    showModalBottomSheet(
      context: context,
      backgroundColor: context.read<AppProvider>().isDark
          ? const Color(0xFF1A1A2E)
          : Colors.white,
      shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(24))),
      builder: (_) => Padding(
        padding: const EdgeInsets.fromLTRB(24, 16, 24, 32),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                  color: Colors.grey.shade400,
                  borderRadius: BorderRadius.circular(2)),
            ),
            const SizedBox(height: 20),
            const Icon(Icons.cast_rounded,
                color: Color(0xFFE63946), size: 44),
            const SizedBox(height: 10),
            Text(
              'Compartir "${widget.item.title}" al TV',
              textAlign: TextAlign.center,
              style: const TextStyle(
                  fontSize: 16, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 4),
            const Text(
              'Celular y TV deben estar en la misma red Wi-Fi',
              textAlign: TextAlign.center,
              style: TextStyle(color: Colors.grey, fontSize: 12),
            ),
            const SizedBox(height: 20),
            _castTile(Icons.tv_rounded, 'Google Chromecast',
                'Android TV · Smart TV con Chromecast', 'chromecast'),
            const SizedBox(height: 8),
            _castTile(Icons.airplay_rounded, 'AirPlay',
                'Apple TV · iPhone · iPad', 'airplay'),
            const SizedBox(height: 8),
            _castTile(Icons.smart_screen_outlined, 'DLNA / Screen Mirror',
                'Samsung · LG · Sony · TCL', 'dlna'),
          ],
        ),
      ),
    );
  }

  Widget _castTile(
      IconData icon, String title, String subtitle, String type) {
    return ListTile(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      tileColor: const Color(0xFFE63946).withOpacity(0.07),
      leading: Icon(icon, color: const Color(0xFFE63946)),
      title: Text(title,
          style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 14)),
      subtitle: Text(subtitle,
          style: const TextStyle(color: Colors.grey, fontSize: 12)),
      trailing:
          const Icon(Icons.arrow_forward_ios, color: Colors.grey, size: 14),
      onTap: () {
        Navigator.pop(context);
        _castInstructions(type);
      },
    );
  }

  void _castInstructions(String type) {
    final instructions = {
      'chromecast': '📱 Android:\n'
          '1. Desliza el panel de notificaciones\n'
          '2. Toca "Transmitir" o "Cast"\n'
          '3. Selecciona tu Chromecast\n\n'
          '🍎 iPhone:\n'
          '1. Abre el Centro de Control\n'
          '2. Toca "Duplicar pantalla"\n'
          '3. Selecciona tu Chromecast',
      'airplay': '🍎 iPhone / iPad:\n'
          '1. Abre el Centro de Control\n'
          '   (desliza desde la esquina superior derecha)\n'
          '2. Toca "Duplicar pantalla"\n'
          '3. Selecciona tu Apple TV',
      'dlna': '📱 Android:\n'
          '1. Ve a Configuración → Conexiones\n'
          '2. Busca "Smart View" o "Transmisión de pantalla"\n'
          '3. Selecciona tu Smart TV\n\n'
          '💡 Samsung: usa la app "Smart Things"\n'
          '💡 LG: usa la app "LG ThinQ"',
    };

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: context.read<AppProvider>().isDark
            ? const Color(0xFF1A1A2E)
            : Colors.white,
        title: const Row(children: [
          Icon(Icons.cast_connected_rounded, color: Color(0xFFE63946)),
          SizedBox(width: 8),
          Text('Instrucciones', style: TextStyle(fontSize: 16)),
        ]),
        content: Text(instructions[type] ?? '',
            style: const TextStyle(fontSize: 13, height: 1.7)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Listo',
                style: TextStyle(color: Color(0xFFE63946))),
          ),
        ],
      ),
    );
  }

  Widget _badge(String label, Color color) => Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
        decoration: BoxDecoration(
          color: color.withOpacity(0.2),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(color: color.withOpacity(0.5)),
        ),
        child: Text(label,
            style: TextStyle(
                color: color, fontSize: 11, fontWeight: FontWeight.w600)),
      );

  Widget _episodeThumbPlaceholder() => Container(
        width: 80,
        height: 50,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(8),
        ),
        child: const Icon(Icons.play_circle_outline,
            color: Colors.grey, size: 24),
      );
}

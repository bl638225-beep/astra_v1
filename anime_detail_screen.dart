import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/anime.dart';
import '../models/upcoming.dart';
import '../providers/app_provider.dart';
import '../services/anime_service.dart';
import '../widgets/rating_dialog.dart';
import '../widgets/watch_status_button.dart';
import '../widgets/upcoming_banner.dart';
import 'player_screen.dart';
import 'anime_detail_screen.dart';

class AnimeDetailScreen extends StatefulWidget {
  final Anime anime;
  const AnimeDetailScreen({super.key, required this.anime});

  @override
  State<AnimeDetailScreen> createState() => _AnimeDetailScreenState();
}

class _AnimeDetailScreenState extends State<AnimeDetailScreen> {
  List<Map<String, dynamic>> _episodes = [];
  List<Map<String, dynamic>> _relatedSeasons = [];
  List<Anime> _recommendations = [];
  UpcomingRelease? _upcoming;
  bool _loadingEpisodes = true;
  bool _loadingUpcoming = false;
  String? _consumetId;
  String _currentLang = 'sub-es';

  @override
  void initState() {
    super.initState();
    _currentLang = context.read<AppProvider>().selectedLanguage;
    _loadContent();
  }

  Future<void> _loadContent() async {
    setState(() => _loadingEpisodes = true);
    final id = await AnimeService.getConsumetId(widget.anime.title,
        lang: _currentLang);
    final eps = id != null ? await AnimeService.getEpisodes(id) : <Map<String, dynamic>>[];
    final related = await AnimeService.getRelatedAnime(widget.anime.malId);
    final recs = await AnimeService.getRecommendations(widget.anime.malId);

    // Carga próxima temporada/estreno en paralelo (no bloquea la UI)
    _loadUpcoming();

    if (mounted) {
      setState(() {
        _consumetId = id;
        _episodes = eps;
        _relatedSeasons = related;
        _recommendations = recs;
        _loadingEpisodes = false;
      });
    }
  }

  Future<void> _loadUpcoming() async {
    setState(() => _loadingUpcoming = true);
    final up = await AnimeService.getAnimeUpcoming(widget.anime);
    if (mounted) setState(() { _upcoming = up; _loadingUpcoming = false; });
  }

  void _changeLang(String lang) {
    setState(() => _currentLang = lang);
    _loadContent();
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final isFav = provider.isFavorite(widget.anime.malId);
    final isNotify = provider.isNotifying(widget.anime.malId);
    final existingRating = provider.getRating(widget.anime.malId);
    final spoiler = provider.spoilerMode;

    return Scaffold(
      backgroundColor: bg,
      body: CustomScrollView(
        slivers: [
          // ── AppBar con poster ──
          SliverAppBar(
            expandedHeight: 280,
            pinned: true,
            backgroundColor: isDark ? const Color(0xFF0D0D0D) : Colors.white,
            flexibleSpace: FlexibleSpaceBar(
              background: Stack(
                fit: StackFit.expand,
                children: [
                  CachedNetworkImage(
                    imageUrl: widget.anime.imageUrl,
                    fit: BoxFit.cover,
                  ),
                  Container(
                    decoration: BoxDecoration(
                      gradient: LinearGradient(
                        begin: Alignment.topCenter,
                        end: Alignment.bottomCenter,
                        colors: [
                          Colors.transparent,
                          (isDark
                                  ? const Color(0xFF0D0D0D)
                                  : const Color(0xFFF5F5F5))
                              .withOpacity(0.95),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              // 🔔 Notificaciones
              IconButton(
                icon: Icon(
                  isNotify ? Icons.notifications_active : Icons.notifications_none,
                  color: isNotify ? const Color(0xFFE63946) : Colors.white,
                ),
                tooltip: isNotify ? 'Desactivar notificaciones' : 'Notificar nuevos episodios',
                onPressed: () {
                  provider.toggleNotification(widget.anime.malId);
                  ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                    content: Text(isNotify
                        ? '🔕 Notificaciones desactivadas'
                        : '🔔 Te avisaremos de nuevos episodios'),
                    backgroundColor: const Color(0xFFE63946),
                  ));
                },
              ),
              // ❤️ Favorito
              IconButton(
                icon: Icon(
                  isFav ? Icons.favorite : Icons.favorite_border,
                  color: isFav ? const Color(0xFFE63946) : Colors.white,
                ),
                onPressed: () => provider.toggleFavorite(widget.anime),
              ),
            ],
          ),

          // ── Info principal ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(widget.anime.title,
                      style: TextStyle(
                          color: textColor,
                          fontSize: 22,
                          fontWeight: FontWeight.bold)),
                  if (widget.anime.titleEnglish != widget.anime.title)
                    Text(widget.anime.titleEnglish,
                        style: const TextStyle(color: Colors.grey, fontSize: 14)),
                  const SizedBox(height: 10),

                  // Badges info
                  Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      if (widget.anime.score > 0)
                        _badge('⭐ ${widget.anime.score}', Colors.amber),
                      _badge(widget.anime.type, Colors.blue),
                      if (widget.anime.episodes > 0)
                        _badge('${widget.anime.episodes} eps', Colors.green),
                      _badge(widget.anime.status, Colors.purple),
                      ...widget.anime.genres
                          .take(3)
                          .map((g) => _badge(g, Colors.teal)),
                    ],
                  ),
                  const SizedBox(height: 14),

                  // Calificación del usuario
                  if (existingRating != null)
                    Container(
                      padding: const EdgeInsets.all(10),
                      decoration: BoxDecoration(
                        color: const Color(0xFFFFD700).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                        border: Border.all(
                            color: const Color(0xFFFFD700).withOpacity(0.3)),
                      ),
                      child: Row(
                        children: [
                          Text(
                            '⭐ Tu calificación: ${existingRating.score.toInt()}/10',
                            style: const TextStyle(
                                color: Color(0xFFFFD700),
                                fontWeight: FontWeight.bold),
                          ),
                          const Spacer(),
                          GestureDetector(
                            onTap: () => showDialog(
                              context: context,
                              builder: (_) => RatingDialog(
                                malId: widget.anime.malId,
                                animeTitle: widget.anime.title,
                                imageUrl: widget.anime.imageUrl,
                              ),
                            ),
                            child: const Text('Editar',
                                style: TextStyle(
                                    color: Color(0xFFE63946), fontSize: 12)),
                          ),
                        ],
                      ),
                    ),

                  const SizedBox(height: 12),

                  // Botones de acción
                  Row(
                    children: [
                      // Mi Lista
                      WatchStatusButton(
                        malId: widget.anime.malId,
                        animeTitle: widget.anime.title,
                        imageUrl: widget.anime.imageUrl,
                      ),
                      const SizedBox(width: 10),
                      // Calificar
                      GestureDetector(
                        onTap: () => showDialog(
                          context: context,
                          builder: (_) => RatingDialog(
                            malId: widget.anime.malId,
                            animeTitle: widget.anime.title,
                            imageUrl: widget.anime.imageUrl,
                          ),
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 14, vertical: 8),
                          decoration: BoxDecoration(
                            color: isDark
                                ? const Color(0xFF1A1A2E)
                                : Colors.grey.shade200,
                            borderRadius: BorderRadius.circular(20),
                            border: Border.all(color: Colors.grey.shade500),
                          ),
                          child: const Text('⭐ Calificar',
                              style: TextStyle(
                                  color: Colors.grey,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600)),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 14),

                  // Sinopsis — oculta en modo sin spoilers
                  GestureDetector(
                    onTap: () {
                      if (spoiler) {
                        showDialog(
                          context: context,
                          builder: (_) => AlertDialog(
                            backgroundColor: cardColor,
                            title: Text('Sinopsis',
                                style: TextStyle(color: textColor)),
                            content: Text(widget.anime.synopsis,
                                style: TextStyle(color: textColor)),
                            actions: [
                              TextButton(
                                onPressed: () => Navigator.pop(context),
                                child: const Text('Cerrar',
                                    style:
                                        TextStyle(color: Color(0xFFE63946))),
                              )
                            ],
                          ),
                        );
                      }
                    },
                    child: Stack(
                      children: [
                        Text(
                          widget.anime.synopsis,
                          maxLines: 4,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                              color: spoiler
                                  ? Colors.transparent
                                  : textColor.withOpacity(0.8),
                              fontSize: 13,
                              height: 1.5),
                        ),
                        if (spoiler)
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: isDark
                                  ? const Color(0xFF1A1A2E)
                                  : Colors.grey.shade300,
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(Icons.visibility_off,
                                    color: Colors.grey, size: 16),
                                SizedBox(width: 6),
                                Text('Sinopsis oculta · Toca para ver',
                                    style: TextStyle(
                                        color: Colors.grey, fontSize: 12)),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),

                  // Selector de idioma
                  const SizedBox(height: 16),
                  Text('Idioma / Audio',
                      style: TextStyle(
                          color: textColor,
                          fontWeight: FontWeight.bold,
                          fontSize: 14)),
                  const SizedBox(height: 8),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    child: Row(
                      children: [
                        _langChip('sub-es', '🇪🇸 Sub ES'),
                        _langChip('sub-en', '🇺🇸 Sub EN'),
                        _langChip('dub-es', '🎙️ Dob ES'),
                        _langChip('dub-en', '🎙️ Dob EN'),
                        _langChip('dub-jp', '🇯🇵 JP'),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          // ── 🗓️ PRÓXIMA TEMPORADA / ESTRENO ──────────────────────────────
          SliverToBoxAdapter(
            child: _loadingUpcoming
                ? const SizedBox.shrink()
                : (_upcoming != null
                    ? Padding(
                        padding: const EdgeInsets.fromLTRB(16, 4, 16, 0),
                        child: UpcomingBanner(upcoming: _upcoming!),
                      )
                    : const SizedBox.shrink()),
          ),

          // ── Temporadas relacionadas ──
          if (_relatedSeasons.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 8, 16, 8),
                child: Text('Temporadas / Relacionados',
                    style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 44,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _relatedSeasons.length,
                  itemBuilder: (_, i) {
                    final s = _relatedSeasons[i];
                    return Padding(
                      padding: const EdgeInsets.only(right: 8),
                      child: OutlinedButton(
                        style: OutlinedButton.styleFrom(
                          side: const BorderSide(color: Color(0xFFE63946)),
                          foregroundColor: const Color(0xFFE63946),
                        ),
                        onPressed: () async {
                          final results = await AnimeService.searchAnime(
                              s['name'] ?? '');
                          if (!context.mounted) return;
                          if (results.isNotEmpty) {
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (_) =>
                                    AnimeDetailScreen(anime: results.first),
                              ),
                            );
                          }
                        },
                        child: Text(s['name'] ?? '',
                            style: const TextStyle(fontSize: 12)),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],

          // ── Episodios ──
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
              child: Text('Episodios (${_episodes.length})',
                  style: TextStyle(
                      color: textColor,
                      fontWeight: FontWeight.bold,
                      fontSize: 16)),
            ),
          ),

          if (_loadingEpisodes)
            const SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: EdgeInsets.all(40),
                  child: CircularProgressIndicator(
                      color: Color(0xFFE63946)),
                ),
              ),
            )
          else if (_episodes.isEmpty)
            SliverToBoxAdapter(
              child: Center(
                child: Padding(
                  padding: const EdgeInsets.all(30),
                  child: Text('No se encontraron episodios para este idioma.',
                      style:
                          TextStyle(color: Colors.grey.shade500),
                      textAlign: TextAlign.center),
                ),
              ),
            )
          else
            _buildEpisodeList(isDark, cardColor, textColor, spoiler),

          // ── Recomendaciones ──
          if (_recommendations.isNotEmpty) ...[
            SliverToBoxAdapter(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
                child: Text('🎯 Si te gustó este, prueba...',
                    style: TextStyle(
                        color: textColor,
                        fontWeight: FontWeight.bold,
                        fontSize: 16)),
              ),
            ),
            SliverToBoxAdapter(
              child: SizedBox(
                height: 200,
                child: ListView.builder(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  itemCount: _recommendations.length,
                  itemBuilder: (_, i) {
                    final rec = _recommendations[i];
                    return GestureDetector(
                      onTap: () => Navigator.push(
                        context,
                        MaterialPageRoute(
                          builder: (_) => AnimeDetailScreen(anime: rec),
                        ),
                      ),
                      child: Container(
                        width: 120,
                        margin: const EdgeInsets.only(right: 10),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: CachedNetworkImage(
                                imageUrl: rec.imageUrl,
                                width: 120,
                                height: 155,
                                fit: BoxFit.cover,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              spoiler ? '???' : rec.title,
                              style: TextStyle(
                                  color: textColor, fontSize: 11),
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                            ),
                          ],
                        ),
                      ),
                    );
                  },
                ),
              ),
            ),
          ],

          const SliverToBoxAdapter(child: SizedBox(height: 30)),
        ],
      ),
    );
  }

  SliverList _buildEpisodeList(
      bool isDark, Color cardColor, Color textColor, bool spoiler) {
    return SliverList(
      delegate: SliverChildBuilderDelegate(
        (_, i) {
          final ep = _episodes[i];
          final epId = ep['id']?.toString() ?? '';
          final epNumber = ep['number'] ?? (i + 1);
          final epTitle = spoiler
              ? 'Episodio $epNumber'
              : (ep['title'] ?? 'Episodio $epNumber');
          final provider = context.read<AppProvider>();
          final histEntry = widget.anime.malId != 0
              ? provider.getEpisodeHistory(
                  widget.anime.malId, epNumber)
              : null;

          return Container(
            margin: const EdgeInsets.fromLTRB(16, 0, 16, 8),
            decoration: BoxDecoration(
              color: cardColor,
              borderRadius: BorderRadius.circular(10),
            ),
            child: ListTile(
              leading: Stack(
                children: [
                  Container(
                    width: 44,
                    height: 44,
                    decoration: BoxDecoration(
                      color: histEntry != null
                          ? Colors.green.withOpacity(0.2)
                          : const Color(0xFFE63946),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Center(
                      child: Text(
                        '$epNumber',
                        style: TextStyle(
                            color: histEntry != null
                                ? Colors.green
                                : Colors.white,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                  if (histEntry != null)
                    Positioned(
                      bottom: 0,
                      left: 0,
                      right: 0,
                      child: LinearProgressIndicator(
                        value: histEntry.progress,
                        backgroundColor: Colors.transparent,
                        color: Colors.green,
                        minHeight: 3,
                      ),
                    ),
                ],
              ),
              title: Text(epTitle,
                  style:
                      TextStyle(color: textColor, fontSize: 14)),
              subtitle: histEntry != null
                  ? Text(
                      '${(histEntry.progress * 100).toInt()}% visto',
                      style: const TextStyle(
                          color: Colors.green, fontSize: 11),
                    )
                  : null,
              trailing: const Icon(Icons.play_arrow,
                  color: Color(0xFFE63946)),
              onTap: () => Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (_) => PlayerScreen(
                    episodeId: epId,
                    episodeTitle:
                        '${widget.anime.title} - Ep $epNumber',
                    language: _currentLang,
                    startPosition: histEntry?.position,
                    malId: widget.anime.malId,
                    animeImageUrl: widget.anime.imageUrl,
                    episodeNumber: epNumber,
                    animeTitle: widget.anime.title,
                  ),
                ),
              ),
            ),
          );
        },
        childCount: _episodes.length,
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
                color: color,
                fontSize: 11,
                fontWeight: FontWeight.w600)),
      );

  Widget _langChip(String value, String label) {
    final selected = _currentLang == value;
    return Padding(
      padding: const EdgeInsets.only(right: 8),
      child: ChoiceChip(
        label: Text(label, style: const TextStyle(fontSize: 12)),
        selected: selected,
        selectedColor: const Color(0xFFE63946),
        backgroundColor: context.read<AppProvider>().isDark
            ? const Color(0xFF1A1A2E)
            : Colors.grey.shade200,
        labelStyle:
            TextStyle(color: selected ? Colors.white : Colors.grey),
        onSelected: (_) => _changeLang(value),
      ),
    );
  }
}

import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/anime.dart';
import '../models/upcoming.dart';

// Dominios conocidos de anuncios / trackers que se bloquean
const _adDomains = [
  'doubleclick.net', 'googlesyndication.com', 'googleadservices.com',
  'adservice.google.com', 'ads.yahoo.com', 'amazon-adsystem.com',
  'adsystem.amazon.com', 'adnxs.com', 'rubiconproject.com',
  'pubmatic.com', 'openx.net', 'serving-sys.com', 'rlcdn.com',
  'flashtalking.com', 'moatads.com', 'scorecardresearch.com',
  'quantserve.com', 'taboola.com', 'outbrain.com', 'mgid.com',
  'popcash.net', 'popads.net', 'propellerads.com', 'exoclick.com',
  'trafficjunky.com', 'juicyads.com', 'hilltopads.net',
  'revcontent.com', 'zedo.com', 'yieldmanager.com', 'fastclick.net',
  'advertising.com', 'adform.net', 'criteo.com', 'bidswitch.net',
  'adsrvr.org', 'demdex.net', 'bluekai.com', 'turn.com',
  'casalemedia.com', 'lijit.com', 'sovrn.com', 'sharethrough.com',
];

class AdBlocker {
  /// Retorna true si la URL debe ser bloqueada
  static bool shouldBlock(String url) {
    final uri = Uri.tryParse(url);
    if (uri == null) return false;
    final host = uri.host.toLowerCase();
    for (final domain in _adDomains) {
      if (host == domain || host.endsWith('.$domain')) return true;
    }
    // Bloquear por patrones comunes en la URL
    final path = url.toLowerCase();
    const patterns = [
      '/ads/', '/ad/', '/banner/', '/popup/', '/sponsor/',
      'prebid', 'doubleclick', 'googleads', 'pagead',
    ];
    for (final p in patterns) {
      if (path.contains(p)) return true;
    }
    return false;
  }

  /// Filtra una lista de sources quitando las que sean anuncios
  static List<Map<String, dynamic>> filterSources(
      List<Map<String, dynamic>> sources) {
    return sources
        .where((s) => !shouldBlock((s['url'] ?? '').toString()))
        .toList();
  }
}

class AnimeService {
  static const String _jikanBase = 'https://api.jikan.moe/v4';
  static const String _consumetBase = 'https://api.consumet.org/anime';

  // ── TOP ANIME ──
  static Future<List<Anime>> getTopAnime({int page = 1}) async {
    try {
      final res = await http.get(
          Uri.parse('$_jikanBase/top/anime?page=$page&limit=24'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return (data['data'] as List).map((i) => Anime.fromJson(i)).toList();
      }
    } catch (e) {
      print('getTopAnime error: $e');
    }
    return [];
  }

  // ── TEMPORADA ACTUAL ──
  static Future<List<Anime>> getCurrentSeason() async {
    try {
      final res =
          await http.get(Uri.parse('$_jikanBase/seasons/now?limit=24'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return (data['data'] as List).map((i) => Anime.fromJson(i)).toList();
      }
    } catch (e) {
      print('getCurrentSeason error: $e');
    }
    return [];
  }

  // ── BUSCAR ANIME ──
  static Future<List<Anime>> searchAnime(String query, {int page = 1}) async {
    try {
      final res = await http.get(
          Uri.parse('$_jikanBase/anime?q=$query&page=$page&limit=24'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return (data['data'] as List).map((i) => Anime.fromJson(i)).toList();
      }
    } catch (e) {
      print('searchAnime error: $e');
    }
    return [];
  }

  // ── TODOS LOS ANIMES (paginado) ──
  static Future<List<Anime>> getAllAnime({int page = 1}) async {
    try {
      final res = await http
          .get(Uri.parse('$_jikanBase/anime?page=$page&limit=24&order_by=title'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return (data['data'] as List).map((i) => Anime.fromJson(i)).toList();
      }
    } catch (e) {
      print('getAllAnime error: $e');
    }
    return [];
  }

  // ── POR GÉNERO ──
  static Future<List<Anime>> getByGenre(int genreId, {int page = 1}) async {
    try {
      final res = await http.get(Uri.parse(
          '$_jikanBase/anime?genres=$genreId&page=$page&limit=24&order_by=score&sort=desc'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return (data['data'] as List).map((i) => Anime.fromJson(i)).toList();
      }
    } catch (e) {
      print('getByGenre error: $e');
    }
    return [];
  }

  // ── MÁS POPULARES ──
  static Future<List<Anime>> getMostWatched({int page = 1}) async {
    try {
      final res = await http.get(Uri.parse(
          '$_jikanBase/top/anime?filter=bypopularity&page=$page&limit=24'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return (data['data'] as List).map((i) => Anime.fromJson(i)).toList();
      }
    } catch (e) {
      print('getMostWatched error: $e');
    }
    return [];
  }

  // ── ESTRENOS 2026 ──
  static Future<List<Anime>> getAnime2026({int page = 1}) async {
    try {
      final futures = await Future.wait([
        http.get(Uri.parse('$_jikanBase/seasons/2026/winter?limit=24')),
        http.get(Uri.parse('$_jikanBase/seasons/2026/spring?limit=24')),
        http.get(Uri.parse('$_jikanBase/seasons/2026/summer?limit=24')),
        http.get(Uri.parse('$_jikanBase/seasons/2026/fall?limit=24')),
      ]);
      final List<Anime> all = [];
      for (final res in futures) {
        if (res.statusCode == 200) {
          final data = json.decode(res.body);
          all.addAll(
              (data['data'] as List).map((i) => Anime.fromJson(i)).toList());
        }
      }
      final seen = <int>{};
      return all.where((a) => seen.add(a.malId)).toList();
    } catch (e) {
      print('getAnime2026 error: $e');
    }
    return [];
  }

  // ── TEMPORADAS DE UN ANIME ──
  static Future<List<Map<String, dynamic>>> getAnimeSeasons(int malId) async {
    try {
      final res =
          await http.get(Uri.parse('$_jikanBase/anime/$malId/relations'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final relations = data['data'] as List? ?? [];
        final seasons = <Map<String, dynamic>>[];
        for (final rel in relations) {
          final relation = rel['relation'] ?? '';
          if (relation == 'Sequel' || relation == 'Prequel') {
            for (final entry in (rel['entry'] as List? ?? [])) {
              if (entry['type'] == 'anime') {
                seasons.add({
                  'mal_id': entry['mal_id'],
                  'title': entry['name'],
                  'relation': relation,
                });
              }
            }
          }
        }
        return seasons;
      }
    } catch (e) {
      print('getAnimeSeasons error: $e');
    }
    return [];
  }

  // ── EPISODIOS (Consumet) ──
  static Future<String?> getConsumetId(String title) async {
    try {
      final encoded = Uri.encodeComponent(title);
      final res =
          await http.get(Uri.parse('$_consumetBase/gogoanime/$encoded'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results[0]['id'];
        }
      }
    } catch (e) {
      print('getConsumetId error: $e');
    }
    return null;
  }

  static Future<List<Map<String, dynamic>>> getEpisodes(
      String consumetId) async {
    try {
      final res = await http
          .get(Uri.parse('$_consumetBase/gogoanime/info/$consumetId'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final episodes = data['episodes'] as List?;
        if (episodes != null) {
          return episodes.cast<Map<String, dynamic>>();
        }
      }
    } catch (e) {
      print('getEpisodes error: $e');
    }
    return [];
  }

  // ── STREAM con bloqueo de ads + todas las calidades ──
  static Future<Map<String, dynamic>?> getEpisodeStream(
      String episodeId, String language) async {
    try {
      String server = 'gogocdn';
      if (language.startsWith('dub')) server = 'streamsb';

      final res = await http.get(Uri.parse(
          '$_consumetBase/gogoanime/watch/$episodeId?server=$server'));

      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        List<Map<String, dynamic>> sources =
            List<Map<String, dynamic>>.from(data['sources'] ?? []);

        // ── BLOQUEO DE ANUNCIOS ──
        sources = AdBlocker.filterSources(sources);

        // ── CALIDADES disponibles ──
        // Ordenar: 1080p → 720p → 480p → 360p → default
        const qualityOrder = ['1080p', '720p', '480p', '360p', 'default'];
        sources.sort((a, b) {
          final ai = qualityOrder.indexOf(a['quality'] ?? 'default');
          final bi = qualityOrder.indexOf(b['quality'] ?? 'default');
          return (ai == -1 ? 99 : ai).compareTo(bi == -1 ? 99 : bi);
        });

        // URL por defecto = mejor calidad disponible
        final String? defaultUrl =
            sources.isNotEmpty ? sources[0]['url'] : null;

        // Subtítulos (filtrar ads en URLs de subs también)
        List<Map<String, dynamic>> subs = [];
        final tracks = data['subtitles'] as List?;
        if (tracks != null) {
          subs = tracks
              .where((s) {
                final lang = (s['lang'] ?? '').toString().toLowerCase();
                final url = (s['url'] ?? '').toString();
                return !AdBlocker.shouldBlock(url) &&
                    (lang.contains('spanish') ||
                        lang.contains('english') ||
                        lang.contains('japanese'));
              })
              .map((s) => Map<String, dynamic>.from(s))
              .toList();
        }

        return {
          'url': defaultUrl,
          'sources': sources,   // todas las calidades disponibles
          'subtitles': subs,
        };
      }
    } catch (e) {
      print('getEpisodeStream error: $e');
    }
    return null;
  }

  // ── RELACIONADOS (temporadas) ──
  static Future<List<Map<String, dynamic>>> getRelatedAnime(int malId) async {
    try {
      final res =
          await http.get(Uri.parse('$_jikanBase/anime/$malId/relations'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final relations = data['data'] as List? ?? [];
        final result = <Map<String, dynamic>>[];
        for (final rel in relations) {
          final relation = rel['relation'] ?? '';
          if (['Sequel', 'Prequel', 'Side Story', 'Alternative Version']
              .contains(relation)) {
            for (final entry in (rel['entry'] as List? ?? [])) {
              if (entry['type'] == 'anime') {
                result.add({
                  'mal_id': entry['mal_id'],
                  'name': entry['name'],
                  'relation': relation,
                });
              }
            }
          }
        }
        return result;
      }
    } catch (e) {
      print('getRelatedAnime error: $e');
    }
    return [];
  }

  // ── RECOMENDACIONES INTELIGENTES ──
  static Future<List<Anime>> getRecommendations(int malId) async {
    try {
      final res = await http
          .get(Uri.parse('$_jikanBase/anime/$malId/recommendations'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final entries = data['data'] as List? ?? [];
        return entries
            .take(12)
            .map((e) => Anime.fromJson(e['entry']))
            .toList();
      }
    } catch (e) {
      print('getRecommendations error: $e');
    }
    return [];
  }

  // ── isAdUrl helper ──
  static bool isAdUrl(String url) => AdBlocker.shouldBlock(url);

  // ── Consumet con soporte de idioma ──
  static Future<String?> getConsumetId(String title,
      {String lang = 'sub-es'}) async {
    try {
      final suffix = lang.startsWith('dub') ? ' (Dub)' : '';
      final encoded = Uri.encodeComponent('$title$suffix');
      final res =
          await http.get(Uri.parse('$_consumetBase/gogoanime/$encoded'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        final results = data['results'] as List?;
        if (results != null && results.isNotEmpty) {
          return results[0]['id'];
        }
      }
    } catch (e) {
      print('getConsumetId error: $e');
    }
    return null;
  }

  // ── Perfiles múltiples: stats por usuario ──
  static Future<Map<String, dynamic>> getAnimeStats(int malId) async {
    try {
      final res = await http
          .get(Uri.parse('$_jikanBase/anime/$malId/statistics'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return Map<String, dynamic>.from(data['data'] ?? {});
      }
    } catch (e) {
      print('getAnimeStats error: $e');
    }
    return {};
  }

  // Lista de géneros Jikan con sus IDs
  static const List<Map<String, dynamic>> genres = [
    {'id': 4, 'name': 'Comedia', 'icon': '😂'},
    {'id': 22, 'name': 'Romance', 'icon': '❤️'},
    {'id': 1, 'name': 'Acción', 'icon': '⚔️'},
    {'id': 2, 'name': 'Aventura', 'icon': '🗺️'},
    {'id': 24, 'name': 'Sci-Fi', 'icon': '🚀'},
    {'id': 10, 'name': 'Fantasy', 'icon': '🧙'},
    {'id': 37, 'name': 'Sobrenatural', 'icon': '👻'},
    {'id': 8, 'name': 'Drama', 'icon': '🎭'},
    {'id': 14, 'name': 'Horror', 'icon': '😱'},
    {'id': 7, 'name': 'Misterio', 'icon': '🔍'},
    {'id': 36, 'name': 'Slice of Life', 'icon': '🌸'},
    {'id': 27, 'name': 'Shounen', 'icon': '🔥'},
    {'id': 42, 'name': 'Seinen', 'icon': '💀'},
    {'id': 25, 'name': 'Shoujo', 'icon': '🌹'},
    {'id': 17, 'name': 'Deportes', 'icon': '⚽'},
    {'id': 23, 'name': 'Escolar', 'icon': '📚'},
  ];

  // ─────────────────────────────────────────────────────────────────────────
  // PRÓXIMA TEMPORADA / ESTRENO — ANIME (Jikan API)
  // ─────────────────────────────────────────────────────────────────────────

  /// Detecta si un anime tiene próxima temporada o es un próximo estreno.
  /// - Si status == 'Not yet aired' → es un estreno futuro
  /// - Si hay related con tipo 'Sequel' y ese sequel tiene fecha futura → próxima temporada
  /// - Si el anime está 'Currently Airing' no mostramos nada (ya disponible)
  static Future<UpcomingRelease?> getAnimeUpcoming(Anime anime) async {
    try {
      // Consultar detalle completo para obtener fechas
      final res = await http.get(Uri.parse('$_jikanBase/anime/${anime.malId}/full'));
      if (res.statusCode != 200) return null;
      final data = json.decode(res.body)['data'] as Map<String, dynamic>?;
      if (data == null) return null;

      final status   = (data['status'] ?? '').toString();
      final imgUrl   = data['images']?['jpg']?['large_image_url'] as String? ?? anime.imageUrl;
      final title    = (data['title'] ?? anime.title).toString();

      // ── Caso 1: Anime aún no estrenado (próximo estreno) ──
      if (status == 'Not yet aired') {
        final airedFrom = data['aired']?['from'] as String?;
        DateTime? dt;
        try { if (airedFrom != null) dt = DateTime.parse(airedFrom); } catch (_) {}
        return UpcomingRelease(
          title:       title,
          imageUrl:    imgUrl,
          backdropUrl: '',
          releaseDate: dt,
          type:        'premiere',
          description: 'Próximo estreno',
        );
      }

      // ── Caso 2: Buscar sequel (próxima temporada) ──
      if (status == 'Finished Airing') {
        final relations = data['relations'] as List? ?? [];
        for (final rel in relations) {
          if ((rel['relation'] ?? '').toString() != 'Sequel') continue;
          for (final entry in (rel['entry'] as List? ?? [])) {
            if ((entry['type'] ?? '') != 'anime') continue;
            final sequelId = entry['mal_id'] as int?;
            if (sequelId == null) continue;
            // Consultamos el sequel para ver su estado y fecha
            await Future.delayed(const Duration(milliseconds: 500)); // rate-limit Jikan
            final sr = await http.get(Uri.parse('$_jikanBase/anime/$sequelId'));
            if (sr.statusCode != 200) continue;
            final sd = json.decode(sr.body)['data'] as Map<String, dynamic>?;
            if (sd == null) continue;
            final sStatus   = (sd['status'] ?? '').toString();
            final sTitle    = (sd['title']  ?? entry['name'] ?? title).toString();
            final sPoster   = sd['images']?['jpg']?['large_image_url'] as String?;
            final airedFrom = sd['aired']?['from'] as String?;
            DateTime? dt;
            try { if (airedFrom != null) dt = DateTime.parse(airedFrom); } catch (_) {}

            // Si el sequel no ha salido aún o sale en el futuro → próxima temporada
            if (sStatus == 'Not yet aired' ||
                (dt != null && dt.isAfter(DateTime.now()))) {
              return UpcomingRelease(
                title:       sTitle,
                imageUrl:    sPoster ?? imgUrl,
                backdropUrl: '',
                releaseDate: dt,
                type:        'next_season',
                description: 'Continuación de ${anime.title}',
              );
            }
          }
        }
      }
    } catch (e) {
      print('getAnimeUpcoming error: $e');
    }
    return null;
  }

  /// Lista de animes próximos a estrenar (upcoming season de Jikan)
  static Future<List<Anime>> getUpcomingAnime({int page = 1}) async {
    try {
      final res = await http.get(Uri.parse(
          '$_jikanBase/seasons/upcoming?page=$page&limit=24'));
      if (res.statusCode == 200) {
        final data = json.decode(res.body);
        return (data['data'] as List).map((i) => Anime.fromJson(i)).toList();
      }
    } catch (e) {
      print('getUpcomingAnime error: $e');
    }
    return [];
  }
}

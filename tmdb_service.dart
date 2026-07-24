import 'dart:convert';
import 'package:http/http.dart' as http;
import '../models/upcoming.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TMDB Service — Series · Películas · Kids
// Usa la API pública de TMDB (themoviedb.org)
// Para producción registra tu propia key en https://www.themoviedb.org/settings/api
// ─────────────────────────────────────────────────────────────────────────────

const _tmdbKey  = '4f4e5f456a2a26a2f9c63b4c83c93d5a'; // reemplaza con tu key
const _tmdbBase = 'https://api.themoviedb.org/3';
const _imgBase  = 'https://image.tmdb.org/t/p/w500';
const _bdBase   = 'https://image.tmdb.org/t/p/w780';
const _lang     = 'es-MX';

// ── Modelos ───────────────────────────────────────────────────────────────────

class TmdbItem {
  final int    id;
  final String title;
  final String imageUrl;
  final String backdropUrl;
  final String overview;
  final double rating;
  final String year;
  final String mediaType; // 'movie' | 'tv'

  const TmdbItem({
    required this.id,
    required this.title,
    required this.imageUrl,
    required this.backdropUrl,
    required this.overview,
    required this.rating,
    required this.year,
    required this.mediaType,
  });

  factory TmdbItem.fromJson(Map<String, dynamic> j, String type) {
    final poster   = j['poster_path']   as String?;
    final backdrop = j['backdrop_path'] as String?;
    final rawDate  = (j['release_date'] ?? j['first_air_date'] ?? '') as String;
    return TmdbItem(
      id:          j['id'] as int,
      title:       (j['title'] ?? j['name'] ?? 'Sin título').toString(),
      imageUrl:    poster   != null ? '$_imgBase$poster'   : '',
      backdropUrl: backdrop != null ? '$_bdBase$backdrop'  : '',
      overview:    (j['overview'] ?? '').toString(),
      rating:      ((j['vote_average'] ?? 0) as num).toDouble(),
      year:        rawDate.length >= 4 ? rawDate.substring(0, 4) : '',
      mediaType:   type,
    );
  }
}

class TmdbDetail {
  final List<Map<String, dynamic>> seasons;     // [{number, name, episodeCount, poster}]
  final List<Map<String, dynamic>> cast;         // ['Nombre Apellido', ...]
  final String?                    status;
  final int?                       runtime;
  final int?                       numberOfSeasons;
  final int?                       numberOfEpisodes;
  final List<String>               genres;
  final List<TmdbItem>             similar;

  const TmdbDetail({
    required this.seasons,
    required this.cast,
    this.status,
    this.runtime,
    this.numberOfSeasons,
    this.numberOfEpisodes,
    required this.genres,
    required this.similar,
  });
}

// ── Servicio ──────────────────────────────────────────────────────────────────

class TmdbService {

  // ── helpers ──
  static Uri _u(String path, [Map<String, String>? extra]) {
    final params = {'api_key': _tmdbKey, 'language': _lang, ...?extra};
    return Uri.parse('$_tmdbBase$path').replace(queryParameters: params);
  }

  static Future<Map<String, dynamic>?> _get(Uri uri) async {
    try {
      final res = await http.get(uri);
      if (res.statusCode == 200) return json.decode(res.body);
    } catch (e) {
      print('TMDB error: $e');
    }
    return null;
  }

  static List<TmdbItem> _parse(Map<String, dynamic>? d, String type) {
    if (d == null) return [];
    return ((d['results'] ?? []) as List)
        .map((i) => TmdbItem.fromJson(i as Map<String, dynamic>, type))
        .toList();
  }

  // ──────────────────────────────────────────────────────────────────────────
  // SERIES
  // ──────────────────────────────────────────────────────────────────────────

  /// Series más populares de todos los tiempos
  static Future<List<TmdbItem>> getPopularSeries({int page = 1}) async {
    final d = await _get(_u('/tv/popular', {'page': '$page'}));
    return _parse(d, 'tv');
  }

  /// Series mejor valoradas (all time)
  static Future<List<TmdbItem>> getTopRatedSeries({int page = 1}) async {
    final d = await _get(_u('/tv/top_rated', {'page': '$page'}));
    return _parse(d, 'tv');
  }

  /// Series en emisión hoy
  static Future<List<TmdbItem>> getAiringTodaySeries() async {
    final d = await _get(_u('/tv/airing_today'));
    return _parse(d, 'tv');
  }

  /// Series que se emiten esta semana
  static Future<List<TmdbItem>> getOnAirSeries() async {
    final d = await _get(_u('/tv/on_the_air'));
    return _parse(d, 'tv');
  }

  /// Buscar series
  static Future<List<TmdbItem>> searchSeries(String q, {int page = 1}) async {
    final d = await _get(_u('/search/tv', {'query': q, 'page': '$page'}));
    return _parse(d, 'tv');
  }

  /// Series por género (TV genres)
  static Future<List<TmdbItem>> getSeriesByGenre(int genreId,
      {int page = 1}) async {
    final d = await _get(_u('/discover/tv', {
      'with_genres': '$genreId',
      'sort_by': 'popularity.desc',
      'page': '$page',
    }));
    return _parse(d, 'tv');
  }

  // ──────────────────────────────────────────────────────────────────────────
  // PELÍCULAS
  // ──────────────────────────────────────────────────────────────────────────

  /// Películas populares
  static Future<List<TmdbItem>> getPopularMovies({int page = 1}) async {
    final d = await _get(_u('/movie/popular', {'page': '$page'}));
    return _parse(d, 'movie');
  }

  /// Películas mejor valoradas (all time)
  static Future<List<TmdbItem>> getTopRatedMovies({int page = 1}) async {
    final d = await _get(_u('/movie/top_rated', {'page': '$page'}));
    return _parse(d, 'movie');
  }

  /// Películas en cine ahora
  static Future<List<TmdbItem>> getNowPlayingMovies({int page = 1}) async {
    final d = await _get(_u('/movie/now_playing', {'page': '$page'}));
    return _parse(d, 'movie');
  }

  /// Próximos estrenos
  static Future<List<TmdbItem>> getUpcomingMovies() async {
    final d = await _get(_u('/movie/upcoming'));
    return _parse(d, 'movie');
  }

  /// Buscar películas
  static Future<List<TmdbItem>> searchMovies(String q, {int page = 1}) async {
    final d = await _get(_u('/search/movie', {'query': q, 'page': '$page'}));
    return _parse(d, 'movie');
  }

  /// Películas por género
  static Future<List<TmdbItem>> getMoviesByGenre(int genreId,
      {int page = 1}) async {
    final d = await _get(_u('/discover/movie', {
      'with_genres': '$genreId',
      'sort_by': 'popularity.desc',
      'page': '$page',
    }));
    return _parse(d, 'movie');
  }

  /// Películas por año (para "todas las que han existido")
  static Future<List<TmdbItem>> getMoviesByYear(int year,
      {int page = 1}) async {
    final d = await _get(_u('/discover/movie', {
      'primary_release_year': '$year',
      'sort_by': 'vote_count.desc',
      'page': '$page',
    }));
    return _parse(d, 'movie');
  }

  /// Películas clásicas (antes de 1980)
  static Future<List<TmdbItem>> getClassicMovies({int page = 1}) async {
    final d = await _get(_u('/discover/movie', {
      'primary_release_date.lte': '1980-12-31',
      'sort_by': 'vote_count.desc',
      'vote_count.gte': '200',
      'page': '$page',
    }));
    return _parse(d, 'movie');
  }

  // ──────────────────────────────────────────────────────────────────────────
  // KIDS / FAMILIA
  // ──────────────────────────────────────────────────────────────────────────

  /// Películas para niños (género Family = 10751, Animation = 16)
  static Future<List<TmdbItem>> getKidsMovies({int page = 1}) async {
    final d = await _get(_u('/discover/movie', {
      'with_genres': '10751',
      'sort_by': 'popularity.desc',
      'certification_country': 'US',
      'page': '$page',
    }));
    return _parse(d, 'movie');
  }

  /// Series para niños
  static Future<List<TmdbItem>> getKidsSeries({int page = 1}) async {
    final d = await _get(_u('/discover/tv', {
      'with_genres': '10762', // Kids genre
      'sort_by': 'popularity.desc',
      'page': '$page',
    }));
    return _parse(d, 'tv');
  }

  /// Dibujos animados (Animation)
  static Future<List<TmdbItem>> getKidsCartoons({int page = 1}) async {
    final d = await _get(_u('/discover/tv', {
      'with_genres': '16',
      'sort_by': 'popularity.desc',
      'page': '$page',
    }));
    return _parse(d, 'tv');
  }

  /// Buscar contenido kids
  static Future<List<TmdbItem>> searchKids(String q) async {
    final r = await Future.wait([
      searchMovies(q),
      searchSeries(q),
    ]);
    // Filtramos por géneros familiares
    const familyGenres = {10751, 10762, 16};
    final all = [...r[0], ...r[1]];
    return all;
  }

  // ──────────────────────────────────────────────────────────────────────────
  // DETALLE
  // ──────────────────────────────────────────────────────────────────────────

  static Future<TmdbDetail?> getDetail(int id, String type) async {
    final path = type == 'movie' ? '/movie/$id' : '/tv/$id';
    final extra = type == 'tv'
        ? {'append_to_response': 'credits,recommendations,seasons'}
        : {'append_to_response': 'credits,recommendations'};

    final d = await _get(_u(path, extra));
    if (d == null) return null;

    // ── Reparto
    final credits = d['credits'] as Map<String, dynamic>?;
    final castRaw  = (credits?['cast'] ?? []) as List;
    final cast     = castRaw
        .take(10)
        .map((c) => (c['name'] ?? '').toString())
        .where((n) => n.isNotEmpty)
        .toList();

    // ── Géneros
    final genresList = (d['genres'] ?? []) as List;
    final genres = genresList.map((g) => (g['name'] ?? '').toString()).toList();

    // ── Temporadas (solo TV)
    final seasons = <Map<String, dynamic>>[];
    if (type == 'tv') {
      final seasonsRaw = (d['seasons'] ?? []) as List;
      for (final s in seasonsRaw) {
        final num = (s['season_number'] ?? 0) as int;
        final poster = s['poster_path'] as String?;
        seasons.add({
          'number':       num,
          'name':         s['name'] ?? 'Temporada $num',
          'episodeCount': s['episode_count'] ?? 0,
          'poster':       poster != null ? '$_imgBase$poster' : '',
        });
      }
    }

    // ── Similares
    final recRaw = (d['recommendations']?['results'] ?? []) as List;
    final similar = recRaw
        .take(10)
        .map((i) => TmdbItem.fromJson(i as Map<String, dynamic>, type))
        .toList();

    return TmdbDetail(
      seasons:          seasons,
      cast:             cast,
      status:           d['status'] as String?,
      runtime:          d['runtime'] as int?,
      numberOfSeasons:  d['number_of_seasons'] as int?,
      numberOfEpisodes: d['number_of_episodes'] as int?,
      genres:           genres,
      similar:          similar,
    );
  }

  // ── Episodios de una temporada ───────────────────────────────────────────
  static Future<List<Map<String, dynamic>>> getSeasonEpisodes(
      int tvId, int seasonNumber) async {
    final d = await _get(_u('/tv/$tvId/season/$seasonNumber'));
    if (d == null) return [];
    final eps = (d['episodes'] ?? []) as List;
    return eps.map((e) {
      final still = e['still_path'] as String?;
      return {
        'number':    e['episode_number'] ?? 0,
        'name':      e['name'] ?? '',
        'overview':  e['overview'] ?? '',
        'runtime':   e['runtime'],
        'stillPath': still != null ? 'https://image.tmdb.org/t/p/w300$still' : '',
      };
    }).toList();
  }

  // ── Géneros Movie ─────────────────────────────────────────────────────────
  static const List<Map<String, dynamic>> movieGenres = [
    {'id': 28,    'name': 'Acción',         'icon': '⚔️'},
    {'id': 12,    'name': 'Aventura',        'icon': '🗺️'},
    {'id': 16,    'name': 'Animación',       'icon': '🎨'},
    {'id': 35,    'name': 'Comedia',         'icon': '😂'},
    {'id': 80,    'name': 'Crimen',          'icon': '🔫'},
    {'id': 99,    'name': 'Documental',      'icon': '📰'},
    {'id': 18,    'name': 'Drama',           'icon': '🎭'},
    {'id': 10751, 'name': 'Familia',         'icon': '👨‍👩‍👧'},
    {'id': 14,    'name': 'Fantasía',        'icon': '🧙'},
    {'id': 36,    'name': 'Historia',        'icon': '📜'},
    {'id': 27,    'name': 'Horror',          'icon': '😱'},
    {'id': 10402, 'name': 'Música',          'icon': '🎵'},
    {'id': 9648,  'name': 'Misterio',        'icon': '🔍'},
    {'id': 10749, 'name': 'Romance',         'icon': '❤️'},
    {'id': 878,   'name': 'Ciencia Ficción', 'icon': '🚀'},
    {'id': 10770, 'name': 'TV Movie',        'icon': '📺'},
    {'id': 53,    'name': 'Thriller',        'icon': '😰'},
    {'id': 10752, 'name': 'Guerra',          'icon': '🪖'},
    {'id': 37,    'name': 'Western',         'icon': '🤠'},
  ];

  // ── Géneros TV ────────────────────────────────────────────────────────────
  static const List<Map<String, dynamic>> tvGenres = [
    {'id': 10759, 'name': 'Acción & Aventura','icon': '⚔️'},
    {'id': 16,    'name': 'Animación',         'icon': '🎨'},
    {'id': 35,    'name': 'Comedia',            'icon': '😂'},
    {'id': 80,    'name': 'Crimen',             'icon': '🔫'},
    {'id': 99,    'name': 'Documental',         'icon': '📰'},
    {'id': 18,    'name': 'Drama',              'icon': '🎭'},
    {'id': 10751, 'name': 'Familia',            'icon': '👨‍👩‍👧'},
    {'id': 10762, 'name': 'Kids',               'icon': '🧒'},
    {'id': 9648,  'name': 'Misterio',           'icon': '🔍'},
    {'id': 10763, 'name': 'Noticias',           'icon': '📰'},
    {'id': 10764, 'name': 'Reality',            'icon': '🎤'},
    {'id': 10765, 'name': 'Sci-Fi & Fantasy',   'icon': '🚀'},
    {'id': 10766, 'name': 'Soap',               'icon': '💭'},
    {'id': 10767, 'name': 'Talk',               'icon': '🗣️'},
    {'id': 10768, 'name': 'War & Política',     'icon': '🪖'},
    {'id': 37,    'name': 'Western',            'icon': '🤠'},
  ];

  // ─────────────────────────────────────────────────────────────────────────
  // PRÓXIMAS TEMPORADAS / ESTRENOS (TMDB)
  // Lógica: si la serie tiene una "next_episode_to_air" o "next_season" en
  // su detalle, construimos un UpcomingRelease.
  // ─────────────────────────────────────────────────────────────────────────

  /// Para una serie: devuelve UpcomingRelease si hay próxima temporada/episodio.
  /// Devuelve null si no hay nada pendiente (serie terminada).
  static Future<UpcomingRelease?> getTvUpcoming(TmdbItem item) async {
    final d = await _get(_u('/tv/${item.id}'));
    if (d == null) return null;

    final status = (d['status'] ?? '').toString();
    final poster  = d['poster_path'] as String?;
    final back    = d['backdrop_path'] as String?;
    final imgUrl  = poster != null ? '$_imgBase$poster'  : item.imageUrl;
    final bdUrl   = back   != null ? '$_bdBase$back'     : item.backdropUrl;

    // Próximo episodio (mismo ciclo, nueva temporada o mid-season)
    final nextEp = d['next_episode_to_air'] as Map<String, dynamic>?;
    if (nextEp != null) {
      final rawDate  = nextEp['air_date'] as String?;
      final season   = nextEp['season_number'] as int?;
      final epNum    = nextEp['episode_number'] as int?;
      final epName   = nextEp['name']?.toString() ?? '';
      DateTime? dt;
      try { if (rawDate != null) dt = DateTime.parse(rawDate); } catch (_) {}

      // ¿Es el primer episodio de la próxima temporada?
      final isNewSeason = epNum == 1 && (season ?? 0) > 1;
      return UpcomingRelease(
        title:       item.title,
        imageUrl:    imgUrl,
        backdropUrl: bdUrl,
        releaseDate: dt,
        type:        isNewSeason ? 'next_season' : 'next_episode',
        season:      season,
        description: isNewSeason
            ? 'Temporada $season — Episodio 1: $epName'
            : 'T${season ?? '?'} E${epNum ?? '?'}: $epName',
      );
    }

    // Serie anunciada / en producción pero sin episodios todavía
    if (status == 'In Production' || status == 'Planned' ||
        status == 'Announced' || status == 'Pilot') {
      final firstAir = d['first_air_date'] as String?;
      DateTime? dt;
      try { if (firstAir != null && firstAir.isNotEmpty) dt = DateTime.parse(firstAir); } catch (_) {}
      // Solo mostramos si la fecha de estreno es futura
      if (dt != null && dt.isAfter(DateTime.now())) {
        return UpcomingRelease(
          title:       item.title,
          imageUrl:    imgUrl,
          backdropUrl: bdUrl,
          releaseDate: dt,
          type:        'premiere',
          description: 'Estreno de la serie',
        );
      }
    }

    return null; // serie terminada o sin próximos
  }

  /// Para una película: devuelve UpcomingRelease si aún no se ha estrenado.
  /// Devuelve null si ya está disponible.
  static Future<UpcomingRelease?> getMovieUpcoming(TmdbItem item) async {
    if (item.year.isEmpty) return null;
    final d = await _get(_u('/movie/${item.id}'));
    if (d == null) return null;

    final status   = (d['status'] ?? '').toString();
    final rawDate  = d['release_date'] as String?;
    final poster   = d['poster_path'] as String?;
    final back     = d['backdrop_path'] as String?;

    DateTime? dt;
    try { if (rawDate != null && rawDate.isNotEmpty) dt = DateTime.parse(rawDate); } catch (_) {}

    // Solo si aún no se estrenó
    if (dt != null && dt.isAfter(DateTime.now())) {
      return UpcomingRelease(
        title:       item.title,
        imageUrl:    poster != null ? '$_imgBase$poster'  : item.imageUrl,
        backdropUrl: back   != null ? '$_bdBase$back'     : item.backdropUrl,
        releaseDate: dt,
        type:        'premiere',
        description: status == 'In Production' ? 'En producción' : 'Próximo estreno',
      );
    }
    return null;
  }

  /// Devuelve la lista de próximas temporadas/estrenos para series trending
  static Future<List<UpcomingRelease>> getUpcomingTvList() async {
    final items = await getOnAirSeries();
    final results = <UpcomingRelease>[];
    for (final item in items.take(20)) {
      final up = await getTvUpcoming(item);
      if (up != null && !up.isAvailable) results.add(up);
      if (results.length >= 10) break;
    }
    return results;
  }
}

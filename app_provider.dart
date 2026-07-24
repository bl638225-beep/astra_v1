import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/anime.dart';
import '../models/history.dart';
import '../models/extras.dart';

class AppProvider extends ChangeNotifier {
  ThemeMode _themeMode = ThemeMode.dark;
  String _selectedLanguage = 'sub-es';
  String? _username;
  String? _email;
  bool _isLoggedIn = false;
  bool _spoilerMode = false; // modo sin spoilers

  List<Anime> _favorites = [];
  List<WatchHistory> _history = [];
  List<DownloadedEpisode> _downloads = [];
  List<AnimeRating> _ratings = [];
  List<AnimeListEntry> _watchList = [];
  List<int> _notifyIds = []; // mal_ids con notificaciones activas

  // ── Getters ──
  ThemeMode get themeMode => _themeMode;
  bool get isDark => _themeMode == ThemeMode.dark;
  String get selectedLanguage => _selectedLanguage;
  String? get username => _username;
  String? get email => _email;
  String get avatarLetter =>
      (_username != null && _username!.isNotEmpty)
          ? _username![0].toUpperCase()
          : '?';
  bool get isLoggedIn => _isLoggedIn;
  bool get spoilerMode => _spoilerMode;
  List<Anime> get favorites => _favorites;
  List<WatchHistory> get history => _history;
  List<DownloadedEpisode> get downloads => _downloads;
  List<AnimeRating> get ratings => _ratings;
  List<AnimeListEntry> get watchList => _watchList;
  List<int> get notifyIds => _notifyIds;

  AppProvider() {
    _load();
  }

  Future<void> _load() async {
    final prefs = await SharedPreferences.getInstance();
    _themeMode = (prefs.getString('theme') ?? 'dark') == 'dark'
        ? ThemeMode.dark
        : ThemeMode.light;
    _selectedLanguage = prefs.getString('language') ?? 'sub-es';
    _isLoggedIn = prefs.getBool('isLoggedIn') ?? false;
    _username = prefs.getString('username');
    _email = prefs.getString('email');
    _spoilerMode = prefs.getBool('spoilerMode') ?? false;

    _favorites = (prefs.getStringList('favorites') ?? [])
        .map((j) => Anime.fromJson(json.decode(j)))
        .toList();

    _history = ((prefs.getStringList('history') ?? [])
        .map((j) => WatchHistory.fromJson(json.decode(j)))
        .toList())
      ..sort((a, b) => b.watchedAt.compareTo(a.watchedAt));

    _downloads = (prefs.getStringList('downloads') ?? [])
        .map((j) => DownloadedEpisode.fromJson(json.decode(j)))
        .toList();

    _ratings = (prefs.getStringList('ratings') ?? [])
        .map((j) => AnimeRating.fromJson(json.decode(j)))
        .toList();

    _watchList = (prefs.getStringList('watchList') ?? [])
        .map((j) => AnimeListEntry.fromJson(json.decode(j)))
        .toList();

    _notifyIds = (prefs.getStringList('notifyIds') ?? [])
        .map((s) => int.parse(s))
        .toList();

    notifyListeners();
  }

  Future<SharedPreferences> get _prefs => SharedPreferences.getInstance();

  // ── TEMA ──
  void toggleTheme() async {
    _themeMode =
        _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    (await _prefs).setString(
        'theme', _themeMode == ThemeMode.dark ? 'dark' : 'light');
    notifyListeners();
  }

  // ── IDIOMA ──
  void setLanguage(String lang) async {
    _selectedLanguage = lang;
    (await _prefs).setString('language', lang);
    notifyListeners();
  }

  // ── SPOILER MODE ──
  void toggleSpoilerMode() async {
    _spoilerMode = !_spoilerMode;
    (await _prefs).setBool('spoilerMode', _spoilerMode);
    notifyListeners();
  }

  // ── USUARIO ──
  Future<bool> register(
      String username, String email, String password) async {
    if (username.isEmpty || email.isEmpty || password.length < 6)
      return false;
    final prefs = await _prefs;
    await prefs.setString('reg_username', username);
    await prefs.setString('reg_email', email);
    await prefs.setString('reg_password', password);
    await prefs.setString('reg_joinedAt', DateTime.now().toIso8601String());
    await prefs.setString('username', username);
    await prefs.setString('email', email);
    await prefs.setBool('isLoggedIn', true);
    _username = username;
    _email = email;
    _isLoggedIn = true;
    notifyListeners();
    return true;
  }

  Future<bool> login(String email, String password) async {
    final prefs = await _prefs;
    if (email == prefs.getString('reg_email') &&
        password == prefs.getString('reg_password')) {
      _username = prefs.getString('reg_username');
      _email = email;
      _isLoggedIn = true;
      await prefs.setString('username', _username ?? '');
      await prefs.setString('email', email);
      await prefs.setBool('isLoggedIn', true);
      notifyListeners();
      return true;
    }
    return false;
  }

  Future<void> logout() async {
    (await _prefs).setBool('isLoggedIn', false);
    _isLoggedIn = false;
    _username = null;
    _email = null;
    notifyListeners();
  }

  // ── FAVORITOS ──
  bool isFavorite(int malId) => _favorites.any((a) => a.malId == malId);

  void toggleFavorite(Anime anime) async {
    if (isFavorite(anime.malId)) {
      _favorites.removeWhere((a) => a.malId == anime.malId);
    } else {
      _favorites.add(anime);
    }
    _saveFavorites();
    notifyListeners();
  }

  Future<void> _saveFavorites() async {
    (await _prefs).setStringList(
        'favorites',
        _favorites
            .map((a) => json.encode({
                  'mal_id': a.malId,
                  'title': a.title,
                  'title_english': a.titleEnglish,
                  'images': {'jpg': {'large_image_url': a.imageUrl}},
                  'synopsis': a.synopsis,
                  'score': a.score,
                  'episodes': a.episodes,
                  'status': a.status,
                  'type': a.type,
                  'genres': a.genres.map((g) => {'name': g}).toList(),
                }))
            .toList());
  }

  // ── HISTORIAL ──
  void addToHistory(WatchHistory entry) async {
    _history.removeWhere(
        (h) => h.malId == entry.malId && h.episodeNumber == entry.episodeNumber);
    _history.insert(0, entry);
    if (_history.length > 200) _history = _history.take(200).toList();
    (await _prefs).setStringList(
        'history', _history.map((h) => json.encode(h.toJson())).toList());
    notifyListeners();
  }

  void clearHistory() async {
    _history.clear();
    (await _prefs).remove('history');
    notifyListeners();
  }

  WatchHistory? getEpisodeHistory(int malId, int episodeNumber) {
    try {
      return _history.firstWhere(
          (h) => h.malId == malId && h.episodeNumber == episodeNumber);
    } catch (_) {
      return null;
    }
  }

  // ── DESCARGAS ──
  bool isDownloaded(int malId, int episodeNumber) =>
      _downloads.any((d) => d.malId == malId && d.episodeNumber == episodeNumber);

  void addDownload(DownloadedEpisode dl) async {
    if (!isDownloaded(dl.malId, dl.episodeNumber)) {
      _downloads.add(dl);
      (await _prefs).setStringList(
          'downloads', _downloads.map((d) => json.encode(d.toJson())).toList());
      notifyListeners();
    }
  }

  void removeDownload(int malId, int episodeNumber) async {
    _downloads.removeWhere(
        (d) => d.malId == malId && d.episodeNumber == episodeNumber);
    (await _prefs).setStringList(
        'downloads', _downloads.map((d) => json.encode(d.toJson())).toList());
    notifyListeners();
  }

  // ── RATINGS ──
  AnimeRating? getRating(int malId) {
    try {
      return _ratings.firstWhere((r) => r.malId == malId);
    } catch (_) {
      return null;
    }
  }

  void saveRating(AnimeRating rating) async {
    _ratings.removeWhere((r) => r.malId == rating.malId);
    _ratings.add(rating);
    (await _prefs).setStringList(
        'ratings', _ratings.map((r) => json.encode(r.toJson())).toList());
    notifyListeners();
  }

  void removeRating(int malId) async {
    _ratings.removeWhere((r) => r.malId == malId);
    (await _prefs).setStringList(
        'ratings', _ratings.map((r) => json.encode(r.toJson())).toList());
    notifyListeners();
  }

  // ── LISTA DE SEGUIMIENTO ──
  WatchStatus? getWatchStatus(int malId) {
    try {
      return _watchList.firstWhere((e) => e.malId == malId).status;
    } catch (_) {
      return null;
    }
  }

  void setWatchStatus(
      int malId, String animeTitle, String imageUrl, WatchStatus status) async {
    _watchList.removeWhere((e) => e.malId == malId);
    _watchList.add(AnimeListEntry(
      malId: malId,
      animeTitle: animeTitle,
      imageUrl: imageUrl,
      status: status,
      updatedAt: DateTime.now(),
    ));
    (await _prefs).setStringList(
        'watchList', _watchList.map((e) => json.encode(e.toJson())).toList());
    notifyListeners();
  }

  void removeFromList(int malId) async {
    _watchList.removeWhere((e) => e.malId == malId);
    (await _prefs).setStringList(
        'watchList', _watchList.map((e) => json.encode(e.toJson())).toList());
    notifyListeners();
  }

  List<AnimeListEntry> getListByStatus(WatchStatus status) =>
      _watchList.where((e) => e.status == status).toList();

  // ── NOTIFICACIONES ──
  bool isNotifying(int malId) => _notifyIds.contains(malId);

  void toggleNotification(int malId) async {
    if (_notifyIds.contains(malId)) {
      _notifyIds.remove(malId);
    } else {
      _notifyIds.add(malId);
    }
    (await _prefs).setStringList(
        'notifyIds', _notifyIds.map((id) => id.toString()).toList());
    notifyListeners();
  }

  // ── STATS ──
  int get totalEpisodesWatched => _history.length;
  int get totalAnimeWatched =>
      _history.map((h) => h.malId).toSet().length;
  Duration get totalWatchTime => _history.fold(
      Duration.zero, (acc, h) => acc + h.position);
}

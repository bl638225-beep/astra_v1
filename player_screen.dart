import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:video_player/video_player.dart';
import 'package:chewie/chewie.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import '../services/anime_service.dart';
import '../models/history.dart';
import '../providers/app_provider.dart';

class PlayerScreen extends StatefulWidget {
  final String episodeId;
  final String episodeTitle;
  final String language;
  final Duration? startPosition;
  final bool isLocal;
  final int? malId;
  final String? animeImageUrl;
  final int? episodeNumber;
  final String? animeTitle;

  const PlayerScreen({
    super.key,
    required this.episodeId,
    required this.episodeTitle,
    required this.language,
    this.startPosition,
    this.isLocal = false,
    this.malId,
    this.animeImageUrl,
    this.episodeNumber,
    this.animeTitle,
  });

  @override
  State<PlayerScreen> createState() => _PlayerScreenState();
}

class _PlayerScreenState extends State<PlayerScreen> {
  VideoPlayerController? _videoController;
  ChewieController? _chewieController;
  bool _loading = true;
  String? _errorMessage;
  List<Map<String, dynamic>> _sources = [];
  String? _currentQuality;
  List<Map<String, dynamic>> _subtitles = [];
  String? _activeSubLang;

  // ── Skip intro ──
  bool _showSkipIntro = false;
  static const _introStart = Duration(seconds: 5);
  static const _introEnd = Duration(seconds: 95);

  // ── PiP (Picture in Picture) ──
  bool _pipMode = false;

  @override
  void initState() {
    super.initState();
    SystemChrome.setPreferredOrientations([
      DeviceOrientation.landscapeLeft,
      DeviceOrientation.landscapeRight,
      DeviceOrientation.portraitUp,
    ]);
    _initPlayer();
  }

  Future<void> _initPlayer({String? qualityOverride}) async {
    if (!mounted) return;
    setState(() {
      _loading = true;
      _errorMessage = null;
    });

    if (widget.isLocal) {
      _buildPlayer(widget.episodeId, isFile: true);
      return;
    }

    final data =
        await AnimeService.getEpisodeStream(widget.episodeId, widget.language);
    if (data == null) {
      if (mounted)
        setState(() {
          _loading = false;
          _errorMessage =
              'No se pudo obtener el video. Intenta con otro idioma o calidad.';
        });
      return;
    }

    final sources = (data['sources'] as List?)
            ?.cast<Map<String, dynamic>>() ??
        [];
    final subs = (data['subtitles'] as List?)
            ?.cast<Map<String, dynamic>>() ??
        [];

    // Filtrar anuncios de las fuentes
    final cleanSources = sources
        .where((s) => !AnimeService.isAdUrl(s['url'] ?? ''))
        .toList();

    if (cleanSources.isEmpty) {
      if (mounted)
        setState(() {
          _loading = false;
          _errorMessage = 'No hay fuentes disponibles para este episodio.';
        });
      return;
    }

    String selectedUrl;
    String selectedQuality;

    if (qualityOverride != null) {
      final match = cleanSources.firstWhere(
          (s) => s['quality'] == qualityOverride,
          orElse: () => cleanSources.first);
      selectedUrl = match['url'];
      selectedQuality = match['quality'] ?? 'auto';
    } else {
      final preferred = ['1080p', '720p', '480p', '360p'];
      Map<String, dynamic>? best;
      for (final q in preferred) {
        try {
          best = cleanSources.firstWhere((s) => s['quality'] == q);
          break;
        } catch (_) {}
      }
      best ??= cleanSources.first;
      selectedUrl = best['url'];
      selectedQuality = best['quality'] ?? 'auto';
    }

    if (mounted) {
      setState(() {
        _sources = cleanSources;
        _currentQuality = selectedQuality;
        _subtitles = subs;
        if (subs.isNotEmpty) _activeSubLang = subs.first['lang'];
      });
    }

    _buildPlayer(selectedUrl);
  }

  void _buildPlayer(String url, {bool isFile = false}) async {
    _videoController?.dispose();
    _chewieController?.dispose();

    final ctrl = isFile
        ? VideoPlayerController.contentUri(Uri.parse(url))
        : VideoPlayerController.networkUrl(Uri.parse(url));

    await ctrl.initialize();

    if (widget.startPosition != null) {
      await ctrl.seekTo(widget.startPosition!);
    }

    ctrl.addListener(_onVideoProgress);

    final chewie = ChewieController(
      videoPlayerController: ctrl,
      autoPlay: true,
      looping: false,
      allowFullScreen: true,
      allowMuting: true,
      showControls: true,
      materialProgressColors: ChewieProgressColors(
        playedColor: const Color(0xFFE63946),
        handleColor: const Color(0xFFE63946),
        backgroundColor: Colors.white24,
        bufferedColor: Colors.white38,
      ),
    );

    if (mounted) {
      setState(() {
        _videoController = ctrl;
        _chewieController = chewie;
        _loading = false;
      });
    }
  }

  void _onVideoProgress() {
    if (_videoController == null) return;
    final pos = _videoController!.value.position;
    final total = _videoController!.value.duration;

    // ── Skip intro ──
    final inIntro = pos >= _introStart && pos <= _introEnd;
    if (inIntro != _showSkipIntro && mounted) {
      setState(() => _showSkipIntro = inIntro);
    }

    // ── Guardar historial cada 5 seg ──
    if (pos.inSeconds % 5 == 0 &&
        total.inSeconds > 0 &&
        widget.malId != null) {
      context.read<AppProvider>().addToHistory(WatchHistory(
            malId: widget.malId!,
            animeTitle: widget.animeTitle ?? widget.episodeTitle,
            imageUrl: widget.animeImageUrl ?? '',
            episodeNumber: widget.episodeNumber ?? 0,
            episodeId: widget.episodeId,
            position: pos,
            total: total,
            watchedAt: DateTime.now(),
          ));
    }
  }

  void _changeQuality(String quality) {
    final src = _sources.firstWhere(
      (s) => s['quality'] == quality,
      orElse: () => _sources.first,
    );
    final savedPos = _videoController?.value.position;
    _videoController?.removeListener(_onVideoProgress);
    _initPlayer(qualityOverride: quality).then((_) {
      if (savedPos != null) _videoController?.seekTo(savedPos);
    });
  }

  void _skipIntro() {
    _videoController?.seekTo(_introEnd + const Duration(seconds: 1));
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.black,
      body: SafeArea(
        child: Stack(
          children: [
            // ── Video principal ──
            _loading
                ? const Center(
                    child: SpinKitFoldingCube(
                        color: Color(0xFFE63946), size: 50))
                : _errorMessage != null
                    ? Center(
                        child: Padding(
                          padding: const EdgeInsets.all(30),
                          child: Column(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(Icons.error_outline,
                                  color: Colors.grey, size: 56),
                              const SizedBox(height: 16),
                              Text(_errorMessage!,
                                  textAlign: TextAlign.center,
                                  style: const TextStyle(color: Colors.grey)),
                              const SizedBox(height: 20),
                              ElevatedButton(
                                style: ElevatedButton.styleFrom(
                                    backgroundColor: const Color(0xFFE63946)),
                                onPressed: () => _initPlayer(),
                                child: const Text('Reintentar'),
                              ),
                            ],
                          ),
                        ),
                      )
                    : Chewie(controller: _chewieController!),

            // ── Top bar: título + controles ──
            if (!_loading && _errorMessage == null)
              Positioned(
                top: 0,
                left: 0,
                right: 0,
                child: Container(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Colors.black54, Colors.transparent],
                    ),
                  ),
                  child: Row(
                    children: [
                      IconButton(
                        icon: const Icon(Icons.arrow_back, color: Colors.white),
                        onPressed: () => Navigator.pop(context),
                      ),
                      Expanded(
                        child: Text(
                          widget.episodeTitle,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold,
                              fontSize: 13),
                          overflow: TextOverflow.ellipsis,
                        ),
                      ),

                      // 🚫 ADS indicator
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 6, vertical: 2),
                        decoration: BoxDecoration(
                          color: Colors.green.withOpacity(0.2),
                          borderRadius: BorderRadius.circular(6),
                          border: Border.all(
                              color: Colors.green.withOpacity(0.5)),
                        ),
                        child: const Text('🚫 ADS',
                            style: TextStyle(
                                color: Colors.green, fontSize: 10)),
                      ),
                      const SizedBox(width: 6),

                      // 📺 Calidad
                      if (_sources.isNotEmpty)
                        PopupMenuButton<String>(
                          child: Container(
                            padding: const EdgeInsets.symmetric(
                                horizontal: 8, vertical: 4),
                            decoration: BoxDecoration(
                              color: Colors.white12,
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Text(
                              _qualityLabel(_currentQuality ?? 'auto'),
                              style: const TextStyle(
                                  color: Colors.white, fontSize: 11),
                            ),
                          ),
                          onSelected: _changeQuality,
                          itemBuilder: (_) => _sources
                              .map((s) => PopupMenuItem<String>(
                                    value: s['quality'],
                                    child: Text(
                                        _qualityLabel(s['quality'] ?? 'auto')),
                                  ))
                              .toList(),
                        ),
                      const SizedBox(width: 6),

                      // 🌐 Subtítulos
                      if (_subtitles.isNotEmpty)
                        PopupMenuButton<String>(
                          icon: const Icon(Icons.subtitles,
                              color: Colors.white, size: 20),
                          onSelected: (lang) =>
                              setState(() => _activeSubLang = lang),
                          itemBuilder: (_) => [
                            const PopupMenuItem(
                                value: 'off',
                                child: Text('❌ Sin subtítulos')),
                            ..._subtitles.map((s) => PopupMenuItem(
                                  value: s['lang'],
                                  child: Text(s['lang'] ?? ''),
                                )),
                          ],
                        ),

                      // PiP
                      IconButton(
                        icon: const Icon(Icons.picture_in_picture_alt,
                            color: Colors.white, size: 20),
                        tooltip: 'Picture in Picture',
                        onPressed: () async {
                          await SystemChrome.setEnabledSystemUIMode(
                              SystemUiMode.leanBack);
                          if (mounted)
                            setState(() => _pipMode = true);
                        },
                      ),
                    ],
                  ),
                ),
              ),

            // ── Skip Intro button ──
            if (_showSkipIntro && !_loading)
              Positioned(
                bottom: 80,
                right: 20,
                child: GestureDetector(
                  onTap: _skipIntro,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                        horizontal: 16, vertical: 10),
                    decoration: BoxDecoration(
                      color: Colors.black.withOpacity(0.8),
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: Colors.white30),
                    ),
                    child: const Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.skip_next, color: Colors.white, size: 18),
                        SizedBox(width: 6),
                        Text('Saltar intro',
                            style: TextStyle(
                                color: Colors.white,
                                fontWeight: FontWeight.bold,
                                fontSize: 13)),
                      ],
                    ),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _qualityLabel(String q) {
    switch (q) {
      case '1080p':
        return '🔴 1080p Full HD';
      case '720p':
        return '🟡 720p HD';
      case '480p':
        return '🟢 480p SD';
      case '360p':
        return '⚪ 360p Bajo';
      default:
        return '🔵 Auto';
    }
  }

  @override
  void dispose() {
    _videoController?.removeListener(_onVideoProgress);
    SystemChrome.setPreferredOrientations([DeviceOrientation.portraitUp]);
    SystemChrome.setEnabledSystemUIMode(SystemUiMode.edgeToEdge);
    _videoController?.dispose();
    _chewieController?.dispose();
    super.dispose();
  }
}

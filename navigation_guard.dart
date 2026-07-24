/// NavigationGuard — política de navegación de ASTRA
///
/// REGLA: Todo se abre dentro de la app con Navigator.push().
/// PROHIBIDO: url_launcher, launchUrl, launch(), openUrl() o cualquier
/// método que abra el navegador externo, Play Store u otra app.
///
/// Este archivo centraliza las navegaciones comunes para
/// que ninguna pantalla tenga que improvisar.

import 'package:flutter/material.dart';
import '../models/anime.dart';
import '../screens/anime_detail_screen.dart';
import '../screens/player_screen.dart';

class NavigationGuard {
  /// Abre el detalle de un anime SIEMPRE dentro de la app.
  static void goToAnime(BuildContext context, Anime anime) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => AnimeDetailScreen(anime: anime)),
    );
  }

  /// Abre el reproductor SIEMPRE dentro de la app.
  static void goToPlayer(
    BuildContext context, {
    required String episodeId,
    required String episodeTitle,
    required String language,
    Duration? startPosition,
    bool isLocal = false,
    int? malId,
    String? animeImageUrl,
    int? episodeNumber,
    String? animeTitle,
  }) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => PlayerScreen(
          episodeId: episodeId,
          episodeTitle: episodeTitle,
          language: language,
          startPosition: startPosition,
          isLocal: isLocal,
          malId: malId,
          animeImageUrl: animeImageUrl,
          episodeNumber: episodeNumber,
          animeTitle: animeTitle,
        ),
      ),
    );
  }

  /// Muestra un error amigable si algo falla, sin redirigir afuera.
  static void showError(BuildContext context, String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: const Color(0xFFE63946),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }
}

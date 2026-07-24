import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import '../models/upcoming.dart';

/// Banner de "Próxima temporada / Próximo estreno"
/// Solo se muestra si [upcoming] no es null Y aún no está disponible.
/// Cuando ya está disponible muestra un banner verde "¡Ya disponible!".
class UpcomingBanner extends StatelessWidget {
  final UpcomingRelease upcoming;

  const UpcomingBanner({super.key, required this.upcoming});

  @override
  Widget build(BuildContext context) {
    final available = upcoming.isAvailable;

    // Si ya está disponible → banner de "Ya disponible"
    if (available) {
      return _availableBanner(context);
    }

    // Todavía no ha salido → banner de cuenta regresiva
    return _upcomingBanner(context);
  }

  // ── Banner: cuenta regresiva ───────────────────────────────────────────────
  Widget _upcomingBanner(BuildContext context) {
    final isNextSeason = upcoming.type == 'next_season';
    final label = isNextSeason ? 'PRÓXIMA TEMPORADA' : 'PRÓXIMO ESTRENO';
    final icon  = isNextSeason ? '🎬' : '⭐';

    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A2E), Color(0xFF16213E)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        border: Border.all(color: const Color(0xFFE63946).withOpacity(0.5)),
        boxShadow: [
          BoxShadow(
            color: const Color(0xFFE63946).withOpacity(0.15),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // ── Encabezado ──
          Container(
            width: double.infinity,
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
            decoration: const BoxDecoration(
              color: Color(0xFFE63946),
              borderRadius: BorderRadius.vertical(top: Radius.circular(15)),
            ),
            child: Row(children: [
              Text(icon, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
              Text(
                label,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 12,
                  fontWeight: FontWeight.bold,
                  letterSpacing: 1.2,
                ),
              ),
            ]),
          ),

          // ── Contenido ──
          Padding(
            padding: const EdgeInsets.all(14),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Póster
                if (upcoming.imageUrl.isNotEmpty)
                  ClipRRect(
                    borderRadius: BorderRadius.circular(10),
                    child: CachedNetworkImage(
                      imageUrl: upcoming.imageUrl,
                      width: 70,
                      height: 100,
                      fit: BoxFit.cover,
                      errorWidget: (_, __, ___) => _posterPlaceholder(),
                    ),
                  )
                else
                  _posterPlaceholder(),

                const SizedBox(width: 14),

                // Info
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        upcoming.title,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: Colors.white,
                          fontSize: 15,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      if (upcoming.description.isNotEmpty) ...[
                        const SizedBox(height: 4),
                        Text(
                          upcoming.description,
                          style: TextStyle(
                            color: Colors.grey.shade400,
                            fontSize: 12,
                          ),
                        ),
                      ],
                      const SizedBox(height: 12),

                      // Fecha
                      Row(children: [
                        const Icon(Icons.calendar_today_rounded,
                            color: Color(0xFFE63946), size: 14),
                        const SizedBox(width: 6),
                        Expanded(
                          child: Text(
                            upcoming.releaseDateFormatted,
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 13,
                            ),
                          ),
                        ),
                      ]),

                      const SizedBox(height: 8),

                      // Cuenta regresiva
                      Container(
                        padding: const EdgeInsets.symmetric(
                            horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          color: const Color(0xFFE63946).withOpacity(0.15),
                          borderRadius: BorderRadius.circular(20),
                          border: Border.all(
                              color: const Color(0xFFE63946).withOpacity(0.4)),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(Icons.hourglass_top_rounded,
                                color: Color(0xFFE63946), size: 14),
                            const SizedBox(width: 6),
                            Text(
                              upcoming.daysRemaining,
                              style: const TextStyle(
                                color: Color(0xFFE63946),
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ── Banner: ya disponible ──────────────────────────────────────────────────
  Widget _availableBanner(BuildContext context) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF1B5E20), Color(0xFF2E7D32)],
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.green.withOpacity(0.3),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Row(children: [
        const Icon(Icons.check_circle_rounded, color: Colors.white, size: 28),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                '¡Ya disponible!',
                style: TextStyle(
                    color: Colors.white,
                    fontSize: 15,
                    fontWeight: FontWeight.bold),
              ),
              Text(
                upcoming.title,
                style: const TextStyle(color: Colors.white70, fontSize: 13),
              ),
            ],
          ),
        ),
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
          ),
          child: const Text(
            '▶ Ver ahora',
            style: TextStyle(
                color: Color(0xFF1B5E20),
                fontWeight: FontWeight.bold,
                fontSize: 13),
          ),
        ),
      ]),
    );
  }

  Widget _posterPlaceholder() => Container(
        width: 70,
        height: 100,
        decoration: BoxDecoration(
          color: const Color(0xFF1A1A2E),
          borderRadius: BorderRadius.circular(10),
        ),
        child: const Icon(Icons.movie_outlined, color: Colors.grey, size: 30),
      );
}

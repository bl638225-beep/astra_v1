import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/history.dart';
import 'player_screen.dart';

class HistoryScreen extends StatelessWidget {
  const HistoryScreen({super.key});

  String _formatTime(Duration d) {
    final h = d.inHours;
    final m = d.inMinutes.remainder(60).toString().padLeft(2, '0');
    final s = d.inSeconds.remainder(60).toString().padLeft(2, '0');
    return h > 0 ? '$h:$m:$s' : '$m:$s';
  }

  String _timeAgo(DateTime dt) {
    final diff = DateTime.now().difference(dt);
    if (diff.inMinutes < 1) return 'Ahora mismo';
    if (diff.inMinutes < 60) return 'Hace ${diff.inMinutes} min';
    if (diff.inHours < 24) return 'Hace ${diff.inHours} h';
    if (diff.inDays < 7) return 'Hace ${diff.inDays} días';
    return '${dt.day}/${dt.month}/${dt.year}';
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);
    final card = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final history = provider.history;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Historial'),
        actions: [
          if (history.isNotEmpty)
            TextButton(
              onPressed: () {
                showDialog(
                  context: context,
                  builder: (_) => AlertDialog(
                    title: const Text('Limpiar historial'),
                    content: const Text(
                        '¿Seguro que quieres borrar todo el historial?'),
                    actions: [
                      TextButton(
                          onPressed: () => Navigator.pop(context),
                          child: const Text('Cancelar')),
                      TextButton(
                        onPressed: () {
                          provider.clearHistory();
                          Navigator.pop(context);
                        },
                        child: const Text('Borrar',
                            style:
                                TextStyle(color: Color(0xFFE63946))),
                      ),
                    ],
                  ),
                );
              },
              child: const Text('Limpiar',
                  style: TextStyle(color: Color(0xFFE63946))),
            ),
        ],
      ),
      body: history.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.history,
                      size: 64, color: Colors.grey.shade600),
                  const SizedBox(height: 12),
                  Text('Sin historial aún',
                      style: TextStyle(color: Colors.grey.shade500)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: history.length,
              itemBuilder: (_, i) {
                final h = history[i];
                return Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  decoration: BoxDecoration(
                    color: card,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: InkWell(
                    borderRadius: BorderRadius.circular(12),
                    onTap: () => Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) => PlayerScreen(
                          episodeId: h.episodeId,
                          episodeTitle:
                              '${h.animeTitle} - Ep ${h.episodeNumber}',
                          language: provider.selectedLanguage,
                          startPosition: h.progress < 0.95
                              ? h.position
                              : Duration.zero,
                        ),
                      ),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.all(10),
                      child: Row(
                        children: [
                          // Thumbnail
                          ClipRRect(
                            borderRadius: BorderRadius.circular(8),
                            child: CachedNetworkImage(
                              imageUrl: h.imageUrl,
                              width: 60,
                              height: 80,
                              fit: BoxFit.cover,
                              errorWidget: (_, __, ___) => Container(
                                  width: 60,
                                  height: 80,
                                  color: const Color(0xFF1A1A2E),
                                  child: const Icon(
                                      Icons.broken_image_outlined,
                                      color: Colors.grey)),
                            ),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(h.animeTitle,
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        color: textColor,
                                        fontSize: 13)),
                                Text('Episodio ${h.episodeNumber}',
                                    style: const TextStyle(
                                        color: Color(0xFFE63946),
                                        fontSize: 12)),
                                const SizedBox(height: 6),
                                // Barra de progreso
                                LinearProgressIndicator(
                                  value: h.progress,
                                  backgroundColor: Colors.grey.shade700,
                                  valueColor:
                                      const AlwaysStoppedAnimation<Color>(
                                          Color(0xFFE63946)),
                                  minHeight: 3,
                                ),
                                const SizedBox(height: 4),
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    Text(
                                      '${_formatTime(h.position)} / ${_formatTime(h.total)}',
                                      style: TextStyle(
                                          color: Colors.grey.shade500,
                                          fontSize: 11),
                                    ),
                                    Text(_timeAgo(h.watchedAt),
                                        style: TextStyle(
                                            color: Colors.grey.shade500,
                                            fontSize: 11)),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          const Icon(Icons.play_circle_outline,
                              color: Color(0xFFE63946), size: 28),
                        ],
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

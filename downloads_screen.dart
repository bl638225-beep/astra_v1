import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import 'package:video_player/video_player.dart';
import '../providers/app_provider.dart';
import '../models/history.dart';
import 'player_screen.dart';

class DownloadsScreen extends StatelessWidget {
  const DownloadsScreen({super.key});

  String _formatSize(String path) => '~150 MB';

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);
    final card = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    final downloads = provider.downloads;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(title: const Text('Descargas')),
      body: downloads.isEmpty
          ? Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.download_outlined,
                      size: 64, color: Colors.grey.shade600),
                  const SizedBox(height: 12),
                  Text('Sin descargas',
                      style: TextStyle(color: Colors.grey.shade500)),
                  const SizedBox(height: 6),
                  Text('Descarga episodios para verlos sin internet',
                      style: TextStyle(
                          color: Colors.grey.shade600, fontSize: 12)),
                ],
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.all(12),
              itemCount: downloads.length,
              itemBuilder: (_, i) {
                final d = downloads[i];
                return Dismissible(
                  key: Key('${d.malId}_${d.episodeNumber}'),
                  direction: DismissDirection.endToStart,
                  background: Container(
                    alignment: Alignment.centerRight,
                    padding: const EdgeInsets.only(right: 20),
                    decoration: BoxDecoration(
                      color: Colors.red.shade700,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: const Icon(Icons.delete_outline,
                        color: Colors.white, size: 28),
                  ),
                  onDismissed: (_) =>
                      provider.removeDownload(d.malId, d.episodeNumber),
                  child: Container(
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
                            episodeId: d.localPath,
                            episodeTitle:
                                '${d.animeTitle} - Ep ${d.episodeNumber}',
                            language: provider.selectedLanguage,
                            isLocal: true,
                          ),
                        ),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(10),
                        child: Row(
                          children: [
                            ClipRRect(
                              borderRadius: BorderRadius.circular(8),
                              child: CachedNetworkImage(
                                imageUrl: d.imageUrl,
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
                                  Text(d.animeTitle,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: TextStyle(
                                          fontWeight: FontWeight.bold,
                                          color: textColor,
                                          fontSize: 13)),
                                  Text('Episodio ${d.episodeNumber}',
                                      style: const TextStyle(
                                          color: Color(0xFFE63946),
                                          fontSize: 12)),
                                  const SizedBox(height: 4),
                                  Row(children: [
                                    Icon(Icons.storage_outlined,
                                        size: 13,
                                        color: Colors.grey.shade500),
                                    const SizedBox(width: 4),
                                    Text(_formatSize(d.localPath),
                                        style: TextStyle(
                                            color: Colors.grey.shade500,
                                            fontSize: 11)),
                                    const SizedBox(width: 12),
                                    Icon(Icons.wifi_off,
                                        size: 13,
                                        color: Colors.green.shade400),
                                    const SizedBox(width: 4),
                                    Text('Disponible offline',
                                        style: TextStyle(
                                            color: Colors.green.shade400,
                                            fontSize: 11)),
                                  ]),
                                ],
                              ),
                            ),
                            const Icon(Icons.play_circle_outline,
                                color: Color(0xFFE63946), size: 28),
                          ],
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }
}

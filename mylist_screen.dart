import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:provider/provider.dart';
import '../models/extras.dart';
import '../providers/app_provider.dart';
import '../services/anime_service.dart';
import 'anime_detail_screen.dart';

class MyListScreen extends StatefulWidget {
  const MyListScreen({super.key});

  @override
  State<MyListScreen> createState() => _MyListScreenState();
}

class _MyListScreenState extends State<MyListScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Mi Lista'),
        bottom: TabBar(
          controller: _tabController,
          indicatorColor: const Color(0xFFE63946),
          labelColor: const Color(0xFFE63946),
          unselectedLabelColor: Colors.grey,
          isScrollable: true,
          tabs: WatchStatus.values
              .map((s) => Tab(text: '${s.icon} ${s.label}'))
              .toList(),
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: WatchStatus.values
            .map((status) => _buildStatusList(context, provider, status, isDark))
            .toList(),
      ),
    );
  }

  Widget _buildStatusList(BuildContext context, AppProvider provider,
      WatchStatus status, bool isDark) {
    final entries = provider.getListByStatus(status);
    final cardColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    if (entries.isEmpty) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(status.icon, style: const TextStyle(fontSize: 48)),
            const SizedBox(height: 12),
            Text('No hay animes en "${status.label}"',
                style: TextStyle(color: Colors.grey.shade500)),
          ],
        ),
      );
    }

    return ListView.builder(
      padding: const EdgeInsets.all(12),
      itemCount: entries.length,
      itemBuilder: (_, i) {
        final entry = entries[i];
        return Dismissible(
          key: Key('${entry.malId}'),
          direction: DismissDirection.endToStart,
          background: Container(
            alignment: Alignment.centerRight,
            padding: const EdgeInsets.only(right: 20),
            decoration: BoxDecoration(
              color: Colors.red.shade700,
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Icon(Icons.delete, color: Colors.white),
          ),
          onDismissed: (_) => provider.removeFromList(entry.malId),
          child: GestureDetector(
            onTap: () async {
              final results =
                  await AnimeService.searchAnime(entry.animeTitle);
              if (!context.mounted) return;
              if (results.isNotEmpty) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (_) => AnimeDetailScreen(anime: results.first),
                  ),
                );
              }
            },
            child: Container(
              margin: const EdgeInsets.only(bottom: 10),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: const BorderRadius.horizontal(
                        left: Radius.circular(12)),
                    child: CachedNetworkImage(
                      imageUrl: entry.imageUrl,
                      width: 70,
                      height: 90,
                      fit: BoxFit.cover,
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(entry.animeTitle,
                            style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.w600)),
                        const SizedBox(height: 6),
                        Container(
                          padding: const EdgeInsets.symmetric(
                              horizontal: 8, vertical: 3),
                          decoration: BoxDecoration(
                            color: const Color(0xFFE63946).withOpacity(0.15),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            '${entry.status.icon} ${entry.status.label}',
                            style: const TextStyle(
                                color: Color(0xFFE63946), fontSize: 11),
                          ),
                        ),
                      ],
                    ),
                  ),
                  // Cambiar estado
                  PopupMenuButton<WatchStatus>(
                    icon: const Icon(Icons.more_vert, color: Colors.grey),
                    onSelected: (s) => provider.setWatchStatus(
                        entry.malId, entry.animeTitle, entry.imageUrl, s),
                    itemBuilder: (_) => WatchStatus.values
                        .map((s) => PopupMenuItem(
                              value: s,
                              child: Text('${s.icon} ${s.label}'),
                            ))
                        .toList(),
                  ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    super.dispose();
  }
}

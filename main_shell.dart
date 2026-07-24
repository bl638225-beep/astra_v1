import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

// Secciones principales
import 'home_screen.dart';
import 'series_screen.dart';
import 'movies_screen.dart';
import 'kids_screen.dart';
import 'favorites_screen.dart';
import 'mylist_screen.dart';
import 'history_screen.dart';
import 'downloads_screen.dart';
import 'profiles_screen.dart';
import 'settings_screen.dart';
import 'upcoming_screen.dart';

/// Shell con BottomNavigationBar de 5 secciones completamente separadas:
/// Anime · Series · Películas · Kids · Más
class MainShell extends StatefulWidget {
  const MainShell({super.key});
  @override
  State<MainShell> createState() => _MainShellState();
}

class _MainShellState extends State<MainShell> {
  int _currentIndex = 0;

  // Mantenemos cada sección viva (IndexedStack)
  final List<Widget> _screens = const [
    HomeScreen(),      // 0 — Anime
    SeriesScreen(),    // 1 — Series
    MoviesScreen(),    // 2 — Películas
    KidsScreen(),      // 3 — Kids
    _MoreScreen(),     // 4 — Más
  ];

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().isDark;
    final bg     = isDark ? const Color(0xFF0D0D0D) : Colors.white;
    final accent = const Color(0xFFE63946);

    return Scaffold(
      body: IndexedStack(
        index: _currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: Container(
        decoration: BoxDecoration(
          color: bg,
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 10, offset: Offset(0, -2)),
          ],
        ),
        child: BottomNavigationBar(
          currentIndex: _currentIndex,
          onTap: (i) => setState(() => _currentIndex = i),
          backgroundColor: bg,
          selectedItemColor: accent,
          unselectedItemColor: Colors.grey,
          type: BottomNavigationBarType.fixed,
          selectedFontSize: 11,
          unselectedFontSize: 10,
          items: const [
            BottomNavigationBarItem(
              icon: Text('🎌', style: TextStyle(fontSize: 22)),
              activeIcon: Text('🎌', style: TextStyle(fontSize: 26)),
              label: 'Anime',
            ),
            BottomNavigationBarItem(
              icon: Text('📺', style: TextStyle(fontSize: 22)),
              activeIcon: Text('📺', style: TextStyle(fontSize: 26)),
              label: 'Series',
            ),
            BottomNavigationBarItem(
              icon: Text('🎬', style: TextStyle(fontSize: 22)),
              activeIcon: Text('🎬', style: TextStyle(fontSize: 26)),
              label: 'Películas',
            ),
            BottomNavigationBarItem(
              icon: Text('🧒', style: TextStyle(fontSize: 22)),
              activeIcon: Text('🧒', style: TextStyle(fontSize: 26)),
              label: 'Kids',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.menu_rounded),
              activeIcon: Icon(Icons.menu_open_rounded),
              label: 'Más',
            ),
          ],
        ),
      ),
    );
  }
}

// ── Pantalla "Más" ──────────────────────────────────────────────────────────
class _MoreScreen extends StatelessWidget {
  const _MoreScreen();

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().isDark;
    final bg     = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);

    final items = [
      _MoreItem('🗓️ Próximos Estrenos', 'Anime · Series · Películas',() => _go(context, const UpcomingScreen())),
      _MoreItem('❤️ Favoritos',         'Anime guardado',             () => _go(context, const FavoritesScreen())),
      _MoreItem('📋 Mi Lista',          'Viendo · Pendiente · Más',   () => _go(context, const MyListScreen())),
      _MoreItem('🕐 Historial',         'Retoma donde lo dejaste',    () => _go(context, const HistoryScreen())),
      _MoreItem('📥 Descargas',         'Ver sin internet',           () => _go(context, const DownloadsScreen())),
      _MoreItem('👥 Perfiles',          'Cada uno con su espacio',    () => _go(context, const ProfilesScreen())),
      _MoreItem('⚙️ Ajustes',           'Tema · Idioma · Calidad',    () => _go(context, const SettingsScreen())),
    ];

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF0D0D0D) : Colors.white,
        title: Row(children: [
          Text('⭐ ', style: const TextStyle(fontSize: 22)),
          const Text('ASTRA',
              style: TextStyle(fontWeight: FontWeight.bold)),
        ]),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 16),
            child: CircleAvatar(
              backgroundColor: const Color(0xFFE63946),
              child: Text(
                context.watch<AppProvider>().avatarLetter,
                style: const TextStyle(
                    color: Colors.white, fontWeight: FontWeight.bold),
              ),
            ),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          // Banner de bienvenida
          Container(
            padding: const EdgeInsets.all(20),
            margin: const EdgeInsets.only(bottom: 20),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xFFE63946), Color(0xFFFF6B6B)],
              ),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Hola, ${context.watch<AppProvider>().username ?? 'Usuario'} 👋',
                      style: const TextStyle(
                          color: Colors.white,
                          fontSize: 18,
                          fontWeight: FontWeight.bold),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      'Episodios vistos: ${context.watch<AppProvider>().totalEpisodesWatched}  •  '
                      'Anime: ${context.watch<AppProvider>().totalAnimeWatched}',
                      style: const TextStyle(
                          color: Colors.white70, fontSize: 12),
                    ),
                  ],
                ),
              ),
              const Icon(Icons.play_circle_fill_rounded,
                  color: Colors.white30, size: 50),
            ]),
          ),

          // Opciones
          ...items.map((item) => Card(
                margin: const EdgeInsets.only(bottom: 10),
                color:
                    isDark ? const Color(0xFF1A1A2E) : Colors.white,
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14)),
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(
                      horizontal: 16, vertical: 4),
                  title: Text(item.title,
                      style: TextStyle(
                          fontWeight: FontWeight.w600,
                          color:
                              isDark ? Colors.white : Colors.black87)),
                  subtitle: Text(item.subtitle,
                      style: const TextStyle(
                          color: Colors.grey, fontSize: 12)),
                  trailing: const Icon(Icons.arrow_forward_ios,
                      size: 14, color: Colors.grey),
                  onTap: item.onTap,
                ),
              )),
        ],
      ),
    );
  }

  void _go(BuildContext ctx, Widget screen) {
    Navigator.push(ctx, MaterialPageRoute(builder: (_) => screen));
  }
}

class _MoreItem {
  final String title;
  final String subtitle;
  final VoidCallback onTap;
  const _MoreItem(this.title, this.subtitle, this.onTap);
}

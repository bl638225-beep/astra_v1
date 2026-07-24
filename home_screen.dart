import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import '../models/anime.dart';
import '../providers/app_provider.dart';
import '../services/anime_service.dart';
import 'anime_detail_screen.dart';
import 'favorites_screen.dart';
import 'settings_screen.dart';
import 'history_screen.dart';
import 'downloads_screen.dart';
import 'category_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  // Datos
  List<Anime> _topAnime = [];
  List<Anime> _seasonAnime = [];
  List<Anime> _mostWatched = [];
  List<Anime> _anime2026 = [];
  List<Anime> _allAnime = [];
  List<Anime> _searchResults = [];

  bool _loadingTop = true;
  bool _loadingSeason = true;
  bool _loadingPopular = true;
  bool _loading2026 = true;
  bool _loadingAll = true;
  bool _searching = false;
  bool _loadingMoreAll = false;
  int _allPage = 1;

  final TextEditingController _searchController = TextEditingController();
  final ScrollController _allScrollController = ScrollController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 5, vsync: this);
    _loadData();
    _allScrollController.addListener(_onAllScroll);
  }

  Future<void> _loadData() async {
    final results = await Future.wait([
      AnimeService.getTopAnime(),
      AnimeService.getCurrentSeason(),
      AnimeService.getMostWatched(),
      AnimeService.getAnime2026(),
      AnimeService.getAllAnime(),
    ]);
    if (mounted) {
      setState(() {
        _topAnime = results[0];
        _seasonAnime = results[1];
        _mostWatched = results[2];
        _anime2026 = results[3];
        _allAnime = results[4];
        _loadingTop = false;
        _loadingSeason = false;
        _loadingPopular = false;
        _loading2026 = false;
        _loadingAll = false;
      });
    }
  }

  void _onAllScroll() {
    if (_allScrollController.position.pixels >=
            _allScrollController.position.maxScrollExtent - 200 &&
        !_loadingMoreAll) {
      _loadMoreAll();
    }
  }

  Future<void> _loadMoreAll() async {
    setState(() => _loadingMoreAll = true);
    _allPage++;
    final more = await AnimeService.getAllAnime(page: _allPage);
    if (mounted) {
      setState(() {
        _allAnime.addAll(more);
        _loadingMoreAll = false;
      });
    }
  }

  Future<void> _search(String query) async {
    if (query.isEmpty) return;
    setState(() => _searching = true);
    final results = await AnimeService.searchAnime(query);
    if (mounted) {
      setState(() {
        _searchResults = results;
        _searching = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: Row(
          children: [
            Container(
              width: 28,
              height: 28,
              decoration: BoxDecoration(
                color: const Color(0xFFE63946),
                borderRadius: BorderRadius.circular(6),
              ),
              child: const Icon(Icons.play_arrow_rounded,
                  color: Colors.white, size: 20),
            ),
            const SizedBox(width: 8),
            const Text('ASTRA'),
          ],
        ),
        actions: [
          // Categorías
          IconButton(
            icon: const Icon(Icons.category_outlined),
            color: const Color(0xFFE63946),
            tooltip: 'Categorías',
            onPressed: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const CategoryScreen())),
          ),
          // Tema
          IconButton(
            icon: Icon(
                isDark ? Icons.light_mode_outlined : Icons.dark_mode_outlined),
            color: const Color(0xFFE63946),
            onPressed: () => provider.toggleTheme(),
          ),
          // Perfil
          GestureDetector(
            onTap: () => Navigator.push(context,
                MaterialPageRoute(builder: (_) => const SettingsScreen())),
            child: Container(
              margin: const EdgeInsets.only(right: 12),
              width: 34,
              height: 34,
              decoration: BoxDecoration(
                color: const Color(0xFFE63946),
                shape: BoxShape.circle,
              ),
              child: Center(
                child: Text(
                  provider.isLoggedIn ? provider.avatarLetter : '?',
                  style: const TextStyle(
                      color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ),
        ],
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: const Color(0xFFE63946),
          labelColor: const Color(0xFFE63946),
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: '🔥 Top'),
            Tab(text: '📅 Temporada'),
            Tab(text: '👁️ Más vistos'),
            Tab(text: '🆕 2026'),
            Tab(text: '📚 Todos'),
          ],
        ),
      ),
      drawer: _buildDrawer(isDark, provider),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildAnimeGrid(_topAnime, _loadingTop),
          _buildAnimeGrid(_seasonAnime, _loadingSeason),
          _buildAnimeGrid(_mostWatched, _loadingPopular),
          _buildAnimeGrid(_anime2026, _loading2026),
          _buildAllTab(),
        ],
      ),
    );
  }

  Widget _buildDrawer(bool isDark, AppProvider provider) {
    final bg = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;
    return Drawer(
      backgroundColor: bg,
      child: SafeArea(
        child: Column(
          children: [
            // Header
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(20),
              color: const Color(0xFFE63946),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CircleAvatar(
                    radius: 30,
                    backgroundColor: Colors.white24,
                    child: Text(
                      provider.isLoggedIn ? provider.avatarLetter : '?',
                      style: const TextStyle(
                          fontSize: 26,
                          fontWeight: FontWeight.bold,
                          color: Colors.white),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Text(
                    provider.isLoggedIn
                        ? provider.username ?? 'Usuario'
                        : 'Invitado',
                    style: const TextStyle(
                        color: Colors.white,
                        fontSize: 16,
                        fontWeight: FontWeight.bold),
                  ),
                  if (provider.email != null)
                    Text(provider.email!,
                        style: const TextStyle(
                            color: Colors.white70, fontSize: 12)),
                ],
              ),
            ),
            const SizedBox(height: 8),
            _drawerItem(Icons.favorite, 'Favoritos', textColor, () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const FavoritesScreen()));
            }),
            _drawerItem(Icons.history, 'Historial', textColor, () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const HistoryScreen()));
            }),
            _drawerItem(Icons.download_outlined, 'Descargas', textColor, () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const DownloadsScreen()));
            }),
            _drawerItem(Icons.category_outlined, 'Categorías', textColor, () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const CategoryScreen()));
            }),
            _drawerItem(Icons.settings_outlined, 'Ajustes', textColor, () {
              Navigator.push(context,
                  MaterialPageRoute(builder: (_) => const SettingsScreen()));
            }),
            const Spacer(),
            if (!provider.isLoggedIn)
              Padding(
                padding: const EdgeInsets.all(16),
                child: SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE63946)),
                    onPressed: () {
                      Navigator.pop(context);
                      Navigator.push(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const SettingsScreen()));
                    },
                    child: const Text('Iniciar sesión'),
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  Widget _drawerItem(
      IconData icon, String label, Color textColor, VoidCallback onTap) {
    return ListTile(
      leading: Icon(icon, color: const Color(0xFFE63946)),
      title: Text(label, style: TextStyle(color: textColor)),
      onTap: () {
        Navigator.pop(context);
        onTap();
      },
    );
  }

  Widget _buildAnimeGrid(List<Anime> list, bool loading) {
    if (loading) {
      return const Center(
          child: SpinKitFoldingCube(color: Color(0xFFE63946), size: 50));
    }
    if (list.isEmpty) {
      return const Center(
          child: Text('No hay animes disponibles',
              style: TextStyle(color: Colors.grey)));
    }
    return GridView.builder(
      padding: const EdgeInsets.all(12),
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        childAspectRatio: 0.62,
        crossAxisSpacing: 12,
        mainAxisSpacing: 12,
      ),
      itemCount: list.length,
      itemBuilder: (_, i) => _animeCard(list[i]),
    );
  }

  Widget _buildAllTab() {
    if (_loadingAll) {
      return const Center(
          child: SpinKitFoldingCube(color: Color(0xFFE63946), size: 50));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(12),
          child: TextField(
            controller: _searchController,
            style: TextStyle(
                color: context.read<AppProvider>().isDark
                    ? Colors.white
                    : Colors.black87),
            decoration: InputDecoration(
              hintText: 'Buscar anime...',
              hintStyle: const TextStyle(color: Colors.grey),
              prefixIcon:
                  const Icon(Icons.search, color: Color(0xFFE63946)),
              suffixIcon: IconButton(
                icon: const Icon(Icons.send, color: Color(0xFFE63946)),
                onPressed: () => _search(_searchController.text),
              ),
              filled: true,
              fillColor: context.read<AppProvider>().isDark
                  ? const Color(0xFF1A1A2E)
                  : Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
            ),
            onSubmitted: _search,
          ),
        ),
        Expanded(
          child: _searching
              ? const Center(
                  child: SpinKitFoldingCube(
                      color: Color(0xFFE63946), size: 50))
              : _searchController.text.isNotEmpty
                  ? _buildAnimeGrid(_searchResults, false)
                  : GridView.builder(
                      controller: _allScrollController,
                      padding: const EdgeInsets.all(12),
                      gridDelegate:
                          const SliverGridDelegateWithFixedCrossAxisCount(
                        crossAxisCount: 2,
                        childAspectRatio: 0.62,
                        crossAxisSpacing: 12,
                        mainAxisSpacing: 12,
                      ),
                      itemCount:
                          _allAnime.length + (_loadingMoreAll ? 1 : 0),
                      itemBuilder: (_, i) {
                        if (i == _allAnime.length) {
                          return const Center(
                              child: CircularProgressIndicator(
                                  color: Color(0xFFE63946)));
                        }
                        return _animeCard(_allAnime[i]);
                      },
                    ),
        ),
      ],
    );
  }

  Widget _animeCard(Anime anime) {
    final isDark = context.read<AppProvider>().isDark;
    final cardColor =
        isDark ? const Color(0xFF1A1A2E) : Colors.white;
    return GestureDetector(
      onTap: () => Navigator.push(
          context,
          MaterialPageRoute(
              builder: (_) => AnimeDetailScreen(anime: anime))),
      child: Container(
        decoration: BoxDecoration(
          color: cardColor,
          borderRadius: BorderRadius.circular(12),
          boxShadow: [
            BoxShadow(
                color: Colors.black26,
                blurRadius: 6,
                offset: const Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(12)),
                child: CachedNetworkImage(
                  imageUrl: anime.imageUrl,
                  fit: BoxFit.cover,
                  width: double.infinity,
                  placeholder: (_, __) => Container(
                      color: const Color(0xFF1A1A2E),
                      child: const Icon(Icons.image_outlined,
                          color: Colors.grey)),
                  errorWidget: (_, __, ___) => Container(
                      color: const Color(0xFF1A1A2E),
                      child: const Icon(Icons.broken_image_outlined,
                          color: Colors.grey)),
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    anime.title,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                        color: isDark ? Colors.white : Colors.black87),
                  ),
                  const SizedBox(height: 4),
                  Row(
                    children: [
                      const Icon(Icons.star,
                          color: Colors.amber, size: 12),
                      const SizedBox(width: 3),
                      Text('${anime.score}',
                          style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey.shade500)),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _tabController.dispose();
    _searchController.dispose();
    _allScrollController.dispose();
    super.dispose();
  }
}

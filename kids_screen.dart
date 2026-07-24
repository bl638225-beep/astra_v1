import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter_spinkit/flutter_spinkit.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../services/tmdb_service.dart';
import 'tmdb_detail_screen.dart';

/// Pantalla de Kids/Niños — SOLO contenido familiar y de animación para niños
class KidsScreen extends StatefulWidget {
  const KidsScreen({super.key});
  @override
  State<KidsScreen> createState() => _KidsScreenState();
}

class _KidsScreenState extends State<KidsScreen>
    with SingleTickerProviderStateMixin {
  late TabController _tabController;

  List<TmdbItem> _movies   = [];
  List<TmdbItem> _series   = [];
  List<TmdbItem> _cartoons = [];
  List<TmdbItem> _searchResults = [];

  bool _loadingMovies   = true;
  bool _loadingSeries   = true;
  bool _loadingCartoons = true;
  bool _searching       = false;

  final TextEditingController _searchCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 4, vsync: this);
    _loadAll();
  }

  Future<void> _loadAll() async {
    final r = await Future.wait([
      TmdbService.getKidsMovies(),
      TmdbService.getKidsSeries(),
      TmdbService.getKidsCartoons(),
    ]);
    if (mounted) setState(() {
      _movies         = r[0];
      _series         = r[1];
      _cartoons       = r[2];
      _loadingMovies  = false;
      _loadingSeries  = false;
      _loadingCartoons = false;
    });
  }

  Future<void> _search(String q) async {
    if (q.isEmpty) return;
    setState(() => _searching = true);
    final r = await TmdbService.searchKids(q);
    if (mounted) setState(() { _searchResults = r; _searching = false; });
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.watch<AppProvider>().isDark;
    final bg     = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF0F8FF);

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        backgroundColor: isDark ? const Color(0xFF0D0D0D) : Colors.white,
        title: Row(children: [
          const Text('🧒', style: TextStyle(fontSize: 22)),
          const SizedBox(width: 8),
          Text('Kids', style: TextStyle(
              color: isDark ? Colors.white : Colors.black87,
              fontWeight: FontWeight.bold)),
          const SizedBox(width: 6),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
            decoration: BoxDecoration(
              color: Colors.orange.withOpacity(0.2),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(color: Colors.orange.withOpacity(0.5)),
            ),
            child: const Text('FAMILIA',
                style: TextStyle(
                    color: Colors.orange,
                    fontSize: 10,
                    fontWeight: FontWeight.bold)),
          ),
        ]),
        bottom: TabBar(
          controller: _tabController,
          isScrollable: true,
          indicatorColor: Colors.orange,
          labelColor: Colors.orange,
          unselectedLabelColor: Colors.grey,
          tabs: const [
            Tab(text: '🎬 Películas'),
            Tab(text: '📺 Series'),
            Tab(text: '🎨 Dibujos'),
            Tab(text: '🔍 Buscar'),
          ],
        ),
      ),
      body: TabBarView(
        controller: _tabController,
        children: [
          _buildGrid(_movies, _loadingMovies),
          _buildGrid(_series, _loadingSeries),
          _buildGrid(_cartoons, _loadingCartoons),
          _buildSearchTab(isDark),
        ],
      ),
    );
  }

  Widget _buildSearchTab(bool isDark) {
    return Column(children: [
      Padding(
        padding: const EdgeInsets.all(12),
        child: TextField(
          controller: _searchCtrl,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Buscar para niños...',
            hintStyle: const TextStyle(color: Colors.grey),
            prefixIcon:
                const Icon(Icons.child_care, color: Colors.orange),
            suffixIcon: IconButton(
              icon: const Icon(Icons.send, color: Colors.orange),
              onPressed: () => _search(_searchCtrl.text),
            ),
            filled: true,
            fillColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
            border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none),
          ),
          onSubmitted: _search,
        ),
      ),
      // Atajos rápidos
      Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12),
        child: Wrap(spacing: 8, children: [
          _quickChip('🦁 Disney', 'Disney'),
          _quickChip('🔵 Pixar', 'Pixar'),
          _quickChip('🦸 Marvel Kids', 'Marvel'),
          _quickChip('🐾 Paw Patrol', 'Paw Patrol'),
          _quickChip('🧽 Bob Esponja', 'SpongeBob'),
          _quickChip('🐭 Tom y Jerry', 'Tom Jerry'),
        ]),
      ),
      const SizedBox(height: 8),
      Expanded(
        child: _searching
            ? const Center(
                child: SpinKitFoldingCube(color: Colors.orange, size: 50))
            : _searchResults.isNotEmpty
                ? _buildGrid(_searchResults, false)
                : const Center(
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text('🎠', style: TextStyle(fontSize: 50)),
                        SizedBox(height: 12),
                        Text('Busca tu contenido favorito',
                            style: TextStyle(color: Colors.grey)),
                      ],
                    ),
                  ),
      ),
    ]);
  }

  Widget _quickChip(String label, String query) {
    return ActionChip(
      label: Text(label, style: const TextStyle(fontSize: 12)),
      backgroundColor: Colors.orange.withOpacity(0.15),
      side: BorderSide(color: Colors.orange.withOpacity(0.4)),
      onPressed: () {
        _searchCtrl.text = query;
        _search(query);
      },
    );
  }

  Widget _buildGrid(List<TmdbItem> list, bool loading) {
    if (loading) {
      return const Center(
          child: SpinKitFoldingCube(color: Colors.orange, size: 50));
    }
    if (list.isEmpty) {
      return const Center(
          child: Text('Sin contenido', style: TextStyle(color: Colors.grey)));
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
      itemBuilder: (_, i) => _card(list[i]),
    );
  }

  Widget _card(TmdbItem item) {
    final isDark = context.read<AppProvider>().isDark;
    return GestureDetector(
      onTap: () => Navigator.push(context,
          MaterialPageRoute(builder: (_) => TmdbDetailScreen(item: item))),
      child: Container(
        decoration: BoxDecoration(
          color: isDark ? const Color(0xFF1A1A2E) : Colors.white,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(color: Colors.orange.withOpacity(0.3), width: 1.5),
          boxShadow: const [
            BoxShadow(color: Colors.black26, blurRadius: 6, offset: Offset(0, 2))
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: ClipRRect(
                borderRadius:
                    const BorderRadius.vertical(top: Radius.circular(14)),
                child: item.imageUrl.isNotEmpty
                    ? CachedNetworkImage(
                        imageUrl: item.imageUrl,
                        fit: BoxFit.cover,
                        width: double.infinity,
                        placeholder: (_, __) => _imgPlaceholder(),
                        errorWidget: (_, __, ___) => _imgPlaceholder(),
                      )
                    : _imgPlaceholder(),
              ),
            ),
            Padding(
              padding: const EdgeInsets.all(8),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(item.title,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                          color: isDark ? Colors.white : Colors.black87)),
                  const SizedBox(height: 4),
                  Row(children: [
                    const Icon(Icons.star, color: Colors.amber, size: 12),
                    const SizedBox(width: 3),
                    Text(item.rating.toStringAsFixed(1),
                        style: const TextStyle(fontSize: 11, color: Colors.grey)),
                    const SizedBox(width: 6),
                    Container(
                      padding: const EdgeInsets.symmetric(
                          horizontal: 5, vertical: 1),
                      decoration: BoxDecoration(
                        color: Colors.orange.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: Text(
                        item.mediaType == 'movie' ? '🎬' : '📺',
                        style: const TextStyle(fontSize: 10),
                      ),
                    ),
                  ]),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _imgPlaceholder() => Container(
      color: const Color(0xFF1A1A2E),
      child: const Center(
          child: Text('🎠', style: TextStyle(fontSize: 40))));

  @override
  void dispose() {
    _tabController.dispose();
    _searchCtrl.dispose();
    super.dispose();
  }
}

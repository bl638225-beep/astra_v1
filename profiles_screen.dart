import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';

class ProfilesScreen extends StatefulWidget {
  const ProfilesScreen({super.key});
  @override
  State<ProfilesScreen> createState() => _ProfilesScreenState();
}

class _ProfilesScreenState extends State<ProfilesScreen> {
  final List<Map<String, dynamic>> _profiles = [];
  final _colors = [
    const Color(0xFFE63946),
    Colors.blue,
    Colors.green,
    Colors.orange,
    Colors.purple,
    Colors.teal,
  ];

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  void _loadProfiles() {
    final provider = context.read<AppProvider>();
    setState(() {
      _profiles.clear();
      _profiles.add({
        'name': provider.username ?? 'Principal',
        'color': _colors[0],
        'isActive': true,
        'stats': {
          'watched': provider.totalAnimeWatched,
          'episodes': provider.totalEpisodesWatched,
        }
      });
      // Perfiles adicionales guardados
      for (final p in provider.extraProfiles) {
        _profiles.add({
          'name': p['name'],
          'color': _colors[_profiles.length % _colors.length],
          'isActive': false,
          'stats': {'watched': 0, 'episodes': 0},
        });
      }
    });
  }

  void _addProfile() {
    final ctrl = TextEditingController();
    final provider = context.read<AppProvider>();
    final isDark = provider.isDark;
    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        backgroundColor: isDark ? const Color(0xFF1A1A2E) : Colors.white,
        title: Text('Nuevo perfil',
            style: TextStyle(color: isDark ? Colors.white : Colors.black87)),
        content: TextField(
          controller: ctrl,
          style: TextStyle(color: isDark ? Colors.white : Colors.black87),
          decoration: InputDecoration(
            hintText: 'Nombre del perfil',
            hintStyle: const TextStyle(color: Colors.grey),
            filled: true,
            fillColor: isDark ? const Color(0xFF0D0D1A) : Colors.grey.shade100,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(10),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar',
                style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFE63946)),
            onPressed: () {
              if (ctrl.text.trim().isNotEmpty) {
                provider.addExtraProfile(ctrl.text.trim());
                Navigator.pop(context);
                _loadProfiles();
              }
            },
            child: const Text('Crear'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);
    final textColor = isDark ? Colors.white : Colors.black87;
    final cardColor = isDark ? const Color(0xFF1A1A2E) : Colors.white;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(
        title: const Text('Perfiles'),
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            tooltip: 'Nuevo perfil',
            onPressed: _addProfile,
          ),
        ],
      ),
      body: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
            child: Text('¿Quién está viendo?',
                style: TextStyle(
                    color: textColor,
                    fontSize: 22,
                    fontWeight: FontWeight.bold)),
          ),
          Expanded(
            child: GridView.builder(
              padding: const EdgeInsets.all(16),
              gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                crossAxisCount: 2,
                crossAxisSpacing: 12,
                mainAxisSpacing: 12,
                childAspectRatio: 1.0,
              ),
              itemCount: _profiles.length + 1, // +1 para el botón agregar
              itemBuilder: (_, i) {
                if (i == _profiles.length) {
                  return GestureDetector(
                    onTap: _addProfile,
                    child: Container(
                      decoration: BoxDecoration(
                        color: cardColor,
                        borderRadius: BorderRadius.circular(16),
                        border: Border.all(
                            color: Colors.grey.withOpacity(0.3),
                            style: BorderStyle.solid),
                      ),
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.add_circle_outline,
                              color: Colors.grey.shade500, size: 40),
                          const SizedBox(height: 8),
                          Text('Agregar perfil',
                              style: TextStyle(
                                  color: Colors.grey.shade500, fontSize: 13)),
                        ],
                      ),
                    ),
                  );
                }

                final p = _profiles[i];
                final color = p['color'] as Color;
                final name = p['name'] as String;
                final isActive = p['isActive'] as bool;
                final stats = p['stats'] as Map;

                return GestureDetector(
                  onTap: () {
                    if (!isActive) {
                      ScaffoldMessenger.of(context).showSnackBar(
                        SnackBar(
                          content: Text('Cambiando a perfil: $name'),
                          backgroundColor: const Color(0xFFE63946),
                        ),
                      );
                    }
                    Navigator.pop(context);
                  },
                  child: Container(
                    decoration: BoxDecoration(
                      color: cardColor,
                      borderRadius: BorderRadius.circular(16),
                      border: isActive
                          ? Border.all(
                              color: const Color(0xFFE63946), width: 2)
                          : null,
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Stack(
                          children: [
                            CircleAvatar(
                              radius: 36,
                              backgroundColor: color,
                              child: Text(
                                name[0].toUpperCase(),
                                style: const TextStyle(
                                    color: Colors.white,
                                    fontSize: 28,
                                    fontWeight: FontWeight.bold),
                              ),
                            ),
                            if (isActive)
                              Positioned(
                                bottom: 0,
                                right: 0,
                                child: Container(
                                  padding: const EdgeInsets.all(3),
                                  decoration: const BoxDecoration(
                                    color: Colors.green,
                                    shape: BoxShape.circle,
                                  ),
                                  child: const Icon(Icons.check,
                                      color: Colors.white, size: 12),
                                ),
                              ),
                          ],
                        ),
                        const SizedBox(height: 10),
                        Text(name,
                            style: TextStyle(
                                color: textColor,
                                fontWeight: FontWeight.bold,
                                fontSize: 14)),
                        const SizedBox(height: 4),
                        Text(
                          '${stats['watched']} animes · ${stats['episodes']} eps',
                          style: TextStyle(
                              color: Colors.grey.shade500, fontSize: 11),
                        ),
                        if (isActive)
                          const Padding(
                            padding: EdgeInsets.only(top: 4),
                            child: Text('Activo',
                                style: TextStyle(
                                    color: Colors.green,
                                    fontSize: 11,
                                    fontWeight: FontWeight.bold)),
                          ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}

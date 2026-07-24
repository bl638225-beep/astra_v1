import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import 'auth_screen.dart';

class SettingsScreen extends StatelessWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final isDark = provider.isDark;
    final bg = isDark ? const Color(0xFF0D0D0D) : const Color(0xFFF5F5F5);
    final card = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Scaffold(
      backgroundColor: bg,
      appBar: AppBar(title: const Text('Ajustes')),
      body: ListView(
        children: [
          // ── Perfil ──
          if (provider.isLoggedIn) ...[
            _section('Mi cuenta', isDark),
            Container(
              margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
              decoration: BoxDecoration(
                  color: card, borderRadius: BorderRadius.circular(12)),
              child: Column(
                children: [
                  ListTile(
                    leading: CircleAvatar(
                      backgroundColor: const Color(0xFFE63946),
                      child: Text(provider.avatarLetter,
                          style: const TextStyle(
                              color: Colors.white,
                              fontWeight: FontWeight.bold)),
                    ),
                    title: Text(provider.username ?? '',
                        style: TextStyle(color: textColor)),
                    subtitle: Text(provider.email ?? '',
                        style: const TextStyle(color: Colors.grey)),
                  ),
                  _divider(isDark),
                  ListTile(
                    leading: const Icon(Icons.logout,
                        color: Color(0xFFE63946)),
                    title: const Text('Cerrar sesión',
                        style: TextStyle(color: Color(0xFFE63946))),
                    onTap: () {
                      provider.logout();
                      Navigator.pushReplacement(
                          context,
                          MaterialPageRoute(
                              builder: (_) => const AuthScreen()));
                    },
                  ),
                ],
              ),
            ),
          ] else ...[
            Container(
              margin: const EdgeInsets.all(16),
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                    backgroundColor: const Color(0xFFE63946),
                    minimumSize: const Size(double.infinity, 46)),
                icon: const Icon(Icons.person_outline),
                label: const Text('Iniciar sesión / Registrarse'),
                onPressed: () => Navigator.push(context,
                    MaterialPageRoute(builder: (_) => const AuthScreen())),
              ),
            ),
          ],

          // ── Apariencia ──
          _section('Apariencia', isDark),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
                color: card, borderRadius: BorderRadius.circular(12)),
            child: SwitchListTile(
              activeColor: const Color(0xFFE63946),
              secondary: Icon(
                  isDark ? Icons.dark_mode_outlined : Icons.light_mode_outlined,
                  color: const Color(0xFFE63946)),
              title: Text('Tema oscuro', style: TextStyle(color: textColor)),
              subtitle: Text(isDark ? 'Activado' : 'Desactivado',
                  style: const TextStyle(color: Colors.grey)),
              value: isDark,
              onChanged: (_) => provider.toggleTheme(),
            ),
          ),

          // ── Idioma / Audio ──
          _section('Idioma por defecto', isDark),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
                color: card, borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                _langTile('🇪🇸 Sub Español', 'sub-es', provider, textColor),
                _divider(isDark),
                _langTile('🇺🇸 Sub Inglés', 'sub-en', provider, textColor),
                _divider(isDark),
                _langTile('🎙️ Doblaje Español', 'dub-es', provider, textColor),
                _divider(isDark),
                _langTile('🎙️ Doblaje Inglés', 'dub-en', provider, textColor),
                _divider(isDark),
                _langTile('🇯🇵 Japonés (original)', 'dub-jp', provider, textColor),
              ],
            ),
          ),

          // ── Info app ──
          _section('Información', isDark),
          Container(
            margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
            decoration: BoxDecoration(
                color: card, borderRadius: BorderRadius.circular(12)),
            child: Column(
              children: [
                ListTile(
                  leading: const Icon(Icons.info_outline,
                      color: Color(0xFFE63946)),
                  title: Text('Versión', style: TextStyle(color: textColor)),
                  trailing: const Text('2.0.0',
                      style: TextStyle(color: Colors.grey)),
                ),
              ],
            ),
          ),
          const SizedBox(height: 30),
        ],
      ),
    );
  }

  Widget _section(String title, bool isDark) => Padding(
        padding:
            const EdgeInsets.only(left: 20, top: 16, bottom: 6),
        child: Text(title.toUpperCase(),
            style: const TextStyle(
                color: Color(0xFFE63946),
                fontSize: 11,
                fontWeight: FontWeight.bold,
                letterSpacing: 1.2)),
      );

  Widget _langTile(String label, String value, AppProvider provider,
      Color textColor) {
    final selected = provider.selectedLanguage == value;
    return ListTile(
      title: Text(label, style: TextStyle(color: textColor)),
      trailing: selected
          ? const Icon(Icons.check_circle, color: Color(0xFFE63946))
          : Icon(Icons.radio_button_unchecked,
              color: Colors.grey.shade500),
      onTap: () => provider.setLanguage(value),
    );
  }

  Widget _divider(bool isDark) => Divider(
        height: 1,
        color: isDark ? Colors.white12 : Colors.black12,
        indent: 16,
        endIndent: 16,
      );
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/app_provider.dart';
import '../models/extras.dart';

/// Botón que agrega/quita un anime de la lista personal y muestra el estado actual
class WatchStatusButton extends StatelessWidget {
  final int malId;
  final String animeTitle;
  final String imageUrl;

  const WatchStatusButton({
    super.key,
    required this.malId,
    required this.animeTitle,
    required this.imageUrl,
  });

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<AppProvider>();
    final status = provider.getWatchStatus(malId);
    final isDark = provider.isDark;

    return PopupMenuButton<WatchStatus>(
      tooltip: 'Agregar a mi lista',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
        decoration: BoxDecoration(
          color: status != null
              ? const Color(0xFFE63946)
              : (isDark ? const Color(0xFF1A1A2E) : Colors.grey.shade200),
          borderRadius: BorderRadius.circular(20),
          border: Border.all(
              color: status != null
                  ? const Color(0xFFE63946)
                  : Colors.grey.shade500),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              status != null ? '${status.icon} ${status.label}' : '+ Mi Lista',
              style: TextStyle(
                  color: status != null ? Colors.white : Colors.grey,
                  fontSize: 13,
                  fontWeight: FontWeight.w600),
            ),
            const SizedBox(width: 4),
            Icon(Icons.arrow_drop_down,
                color: status != null ? Colors.white : Colors.grey,
                size: 18),
          ],
        ),
      ),
      onSelected: (s) =>
          provider.setWatchStatus(malId, animeTitle, imageUrl, s),
      itemBuilder: (_) => [
        ...WatchStatus.values.map((s) => PopupMenuItem(
              value: s,
              child: Text('${s.icon} ${s.label}'),
            )),
        if (status != null)
          PopupMenuItem(
            value: null as dynamic,
            onTap: () => provider.removeFromList(malId),
            child: const Text('🗑️ Quitar de la lista',
                style: TextStyle(color: Colors.red)),
          ),
      ],
    );
  }
}

import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../models/extras.dart';
import '../providers/app_provider.dart';

class RatingDialog extends StatefulWidget {
  final int malId;
  final String animeTitle;
  final String imageUrl;

  const RatingDialog({
    super.key,
    required this.malId,
    required this.animeTitle,
    required this.imageUrl,
  });

  @override
  State<RatingDialog> createState() => _RatingDialogState();
}

class _RatingDialogState extends State<RatingDialog> {
  double _score = 5.0;
  final _reviewCtrl = TextEditingController();

  @override
  void initState() {
    super.initState();
    final existing =
        context.read<AppProvider>().getRating(widget.malId);
    if (existing != null) {
      _score = existing.score;
      _reviewCtrl.text = existing.review;
    }
  }

  @override
  Widget build(BuildContext context) {
    final isDark = context.read<AppProvider>().isDark;
    final bg = isDark ? const Color(0xFF1A1A2E) : Colors.white;
    final textColor = isDark ? Colors.white : Colors.black87;

    return Dialog(
      backgroundColor: bg,
      shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Calificar', style: TextStyle(
                color: textColor,
                fontWeight: FontWeight.bold,
                fontSize: 18)),
            const SizedBox(height: 4),
            Text(widget.animeTitle,
                style: const TextStyle(color: Color(0xFFE63946)),
                textAlign: TextAlign.center),
            const SizedBox(height: 20),
            // Estrellas
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: List.generate(10, (i) {
                final starVal = (i + 1).toDouble();
                return GestureDetector(
                  onTap: () => setState(() => _score = starVal),
                  child: Icon(
                    starVal <= _score ? Icons.star : Icons.star_border,
                    color: const Color(0xFFFFD700),
                    size: 28,
                  ),
                );
              }),
            ),
            const SizedBox(height: 8),
            Text('${_score.toInt()} / 10',
                style: TextStyle(
                    color: const Color(0xFFE63946),
                    fontWeight: FontWeight.bold,
                    fontSize: 20)),
            const SizedBox(height: 16),
            TextField(
              controller: _reviewCtrl,
              maxLines: 3,
              style: TextStyle(color: textColor),
              decoration: InputDecoration(
                hintText: 'Escribe tu reseña (opcional)...',
                hintStyle: const TextStyle(color: Colors.grey),
                filled: true,
                fillColor:
                    isDark ? const Color(0xFF0D0D1A) : Colors.grey.shade100,
                border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(10),
                    borderSide: BorderSide.none),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton(
                    onPressed: () => Navigator.pop(context),
                    style: OutlinedButton.styleFrom(
                        side: const BorderSide(color: Colors.grey)),
                    child: const Text('Cancelar',
                        style: TextStyle(color: Colors.grey)),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                        backgroundColor: const Color(0xFFE63946)),
                    onPressed: () {
                      context.read<AppProvider>().saveRating(
                            AnimeRating(
                              malId: widget.malId,
                              animeTitle: widget.animeTitle,
                              imageUrl: widget.imageUrl,
                              score: _score,
                              review: _reviewCtrl.text.trim(),
                              ratedAt: DateTime.now(),
                            ),
                          );
                      Navigator.pop(context);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('⭐ Calificación guardada'),
                          backgroundColor: Color(0xFFE63946),
                        ),
                      );
                    },
                    child: const Text('Guardar'),
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _reviewCtrl.dispose();
    super.dispose();
  }
}

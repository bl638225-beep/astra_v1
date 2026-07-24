// ── Modelo para próximos estrenos ─────────────────────────────────────────────
class UpcomingRelease {
  final String title;
  final String imageUrl;
  final String backdropUrl;
  final DateTime? releaseDate;
  final String type;       // 'next_season' | 'premiere' | 'next_episode'
  final int?    season;    // nro de temporada si aplica
  final String  description;

  const UpcomingRelease({
    required this.title,
    required this.imageUrl,
    required this.backdropUrl,
    this.releaseDate,
    required this.type,
    this.season,
    required this.description,
  });

  bool get isAvailable {
    if (releaseDate == null) return false;
    return DateTime.now().isAfter(releaseDate!);
  }

  bool get hasDate => releaseDate != null;

  String get releaseDateFormatted {
    if (releaseDate == null) return 'Fecha por confirmar';
    final d = releaseDate!;
    const months = [
      '', 'enero', 'febrero', 'marzo', 'abril', 'mayo', 'junio',
      'julio', 'agosto', 'septiembre', 'octubre', 'noviembre', 'diciembre'
    ];
    return '${d.day} de ${months[d.month]} de ${d.year}';
  }

  String get daysRemaining {
    if (releaseDate == null) return '';
    final diff = releaseDate!.difference(DateTime.now());
    if (diff.isNegative) return 'Disponible ahora';
    if (diff.inDays == 0) return '¡Hoy!';
    if (diff.inDays == 1) return 'Mañana';
    return 'En ${diff.inDays} días';
  }
}

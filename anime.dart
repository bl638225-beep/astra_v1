class Anime {
  final int malId;
  final String title;
  final String titleEnglish;
  final String imageUrl;
  final String synopsis;
  final double score;
  final int episodes;
  final String status;
  final String type;
  final List<String> genres;
  final DateTime? airedFrom;
  final DateTime? airedTo;

  Anime({
    required this.malId,
    required this.title,
    required this.titleEnglish,
    required this.imageUrl,
    required this.synopsis,
    required this.score,
    required this.episodes,
    required this.status,
    required this.type,
    required this.genres,
    this.airedFrom,
    this.airedTo,
  });

  factory Anime.fromJson(Map<String, dynamic> json) {
    List<String> genreList = [];
    if (json['genres'] != null) {
      genreList = (json['genres'] as List)
          .map((g) => g['name'].toString())
          .toList();
    }

    DateTime? from;
    DateTime? to;
    try {
      final aired = json['aired'];
      if (aired != null) {
        if (aired['from'] != null) from = DateTime.tryParse(aired['from']);
        if (aired['to']   != null) to   = DateTime.tryParse(aired['to']);
      }
    } catch (_) {}

    return Anime(
      malId:        json['mal_id'] ?? 0,
      title:        json['title'] ?? 'Sin título',
      titleEnglish: json['title_english'] ?? json['title'] ?? 'Sin título',
      imageUrl:     json['images']?['jpg']?['large_image_url'] ?? '',
      synopsis:     json['synopsis'] ?? 'Sin sinopsis disponible.',
      score:        (json['score'] ?? 0.0).toDouble(),
      episodes:     json['episodes'] ?? 0,
      status:       json['status'] ?? 'Desconocido',
      type:         json['type'] ?? 'TV',
      genres:       genreList,
      airedFrom:    from,
      airedTo:      to,
    );
  }
}

class Episode {
  final int number;
  final String title;
  final String url;

  Episode({
    required this.number,
    required this.title,
    required this.url,
  });
}

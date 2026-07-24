// Modelos extra: Rating, Lista personalizada, Perfil
class AnimeRating {
  final int malId;
  final String animeTitle;
  final String imageUrl;
  final double score; // 1.0 - 10.0
  final String review;
  final DateTime ratedAt;

  AnimeRating({
    required this.malId,
    required this.animeTitle,
    required this.imageUrl,
    required this.score,
    required this.review,
    required this.ratedAt,
  });

  Map<String, dynamic> toJson() => {
        'malId': malId,
        'animeTitle': animeTitle,
        'imageUrl': imageUrl,
        'score': score,
        'review': review,
        'ratedAt': ratedAt.toIso8601String(),
      };

  factory AnimeRating.fromJson(Map<String, dynamic> j) => AnimeRating(
        malId: j['malId'],
        animeTitle: j['animeTitle'],
        imageUrl: j['imageUrl'],
        score: (j['score'] as num).toDouble(),
        review: j['review'] ?? '',
        ratedAt: DateTime.parse(j['ratedAt']),
      );
}

enum WatchStatus { watching, pending, completed, dropped }

extension WatchStatusLabel on WatchStatus {
  String get label {
    switch (this) {
      case WatchStatus.watching:
        return 'Viendo';
      case WatchStatus.pending:
        return 'Pendiente';
      case WatchStatus.completed:
        return 'Terminado';
      case WatchStatus.dropped:
        return 'Abandonado';
    }
  }

  String get icon {
    switch (this) {
      case WatchStatus.watching:
        return '▶️';
      case WatchStatus.pending:
        return '🕐';
      case WatchStatus.completed:
        return '✅';
      case WatchStatus.dropped:
        return '❌';
    }
  }
}

class AnimeListEntry {
  final int malId;
  final String animeTitle;
  final String imageUrl;
  final WatchStatus status;
  final DateTime updatedAt;

  AnimeListEntry({
    required this.malId,
    required this.animeTitle,
    required this.imageUrl,
    required this.status,
    required this.updatedAt,
  });

  Map<String, dynamic> toJson() => {
        'malId': malId,
        'animeTitle': animeTitle,
        'imageUrl': imageUrl,
        'status': status.index,
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory AnimeListEntry.fromJson(Map<String, dynamic> j) => AnimeListEntry(
        malId: j['malId'],
        animeTitle: j['animeTitle'],
        imageUrl: j['imageUrl'],
        status: WatchStatus.values[j['status']],
        updatedAt: DateTime.parse(j['updatedAt']),
      );
}

class UserProfile {
  final String username;
  final String email;
  final String? avatarPath;
  final DateTime joinedAt;
  int totalWatched;
  int totalEpisodes;

  UserProfile({
    required this.username,
    required this.email,
    this.avatarPath,
    required this.joinedAt,
    this.totalWatched = 0,
    this.totalEpisodes = 0,
  });

  Map<String, dynamic> toJson() => {
        'username': username,
        'email': email,
        'avatarPath': avatarPath,
        'joinedAt': joinedAt.toIso8601String(),
        'totalWatched': totalWatched,
        'totalEpisodes': totalEpisodes,
      };

  factory UserProfile.fromJson(Map<String, dynamic> j) => UserProfile(
        username: j['username'],
        email: j['email'],
        avatarPath: j['avatarPath'],
        joinedAt: DateTime.parse(j['joinedAt']),
        totalWatched: j['totalWatched'] ?? 0,
        totalEpisodes: j['totalEpisodes'] ?? 0,
      );
}

import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../models/anime.dart';

class WatchHistory {
  final int malId;
  final String animeTitle;
  final String imageUrl;
  final int episodeNumber;
  final String episodeId;
  final Duration position;
  final Duration total;
  final DateTime watchedAt;

  WatchHistory({
    required this.malId,
    required this.animeTitle,
    required this.imageUrl,
    required this.episodeNumber,
    required this.episodeId,
    required this.position,
    required this.total,
    required this.watchedAt,
  });

  double get progress =>
      total.inSeconds > 0 ? position.inSeconds / total.inSeconds : 0;

  Map<String, dynamic> toJson() => {
        'malId': malId,
        'animeTitle': animeTitle,
        'imageUrl': imageUrl,
        'episodeNumber': episodeNumber,
        'episodeId': episodeId,
        'positionSec': position.inSeconds,
        'totalSec': total.inSeconds,
        'watchedAt': watchedAt.toIso8601String(),
      };

  factory WatchHistory.fromJson(Map<String, dynamic> j) => WatchHistory(
        malId: j['malId'],
        animeTitle: j['animeTitle'],
        imageUrl: j['imageUrl'],
        episodeNumber: j['episodeNumber'],
        episodeId: j['episodeId'],
        position: Duration(seconds: j['positionSec']),
        total: Duration(seconds: j['totalSec']),
        watchedAt: DateTime.parse(j['watchedAt']),
      );
}

class DownloadedEpisode {
  final int malId;
  final String animeTitle;
  final String imageUrl;
  final int episodeNumber;
  final String localPath;
  final DateTime downloadedAt;

  DownloadedEpisode({
    required this.malId,
    required this.animeTitle,
    required this.imageUrl,
    required this.episodeNumber,
    required this.localPath,
    required this.downloadedAt,
  });

  Map<String, dynamic> toJson() => {
        'malId': malId,
        'animeTitle': animeTitle,
        'imageUrl': imageUrl,
        'episodeNumber': episodeNumber,
        'localPath': localPath,
        'downloadedAt': downloadedAt.toIso8601String(),
      };

  factory DownloadedEpisode.fromJson(Map<String, dynamic> j) =>
      DownloadedEpisode(
        malId: j['malId'],
        animeTitle: j['animeTitle'],
        imageUrl: j['imageUrl'],
        episodeNumber: j['episodeNumber'],
        localPath: j['localPath'],
        downloadedAt: DateTime.parse(j['downloadedAt']),
      );
}

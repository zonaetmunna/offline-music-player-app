import 'package:flutter/foundation.dart';

@immutable
class Album {
  const new({
    required this.id,
    required this.title,
    required this.artist,
    required this.songCount,
    required this.totalDuration,
  });

  final int id;
  final String title;
  final String artist;
  final int songCount;
  final Duration totalDuration;

  @override
  bool operator ==(Object other) => other is Album && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

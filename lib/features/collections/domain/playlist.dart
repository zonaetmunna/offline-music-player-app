import 'package:flutter/foundation.dart';

@immutable
class Playlist {
  const new({
    required this.id,
    required this.name,
    required this.songCount,
    required this.updatedAt,
  });

  final int id;
  final String name;
  final int songCount;
  final DateTime updatedAt;

  @override
  bool operator ==(Object other) =>
      other is Playlist &&
      other.id == id &&
      other.name == name &&
      other.songCount == songCount;

  @override
  int get hashCode => Object.hash(id, name, songCount);
}

/// Trims and validates a playlist name. Returns null when it is unusable.
String? cleanPlaylistName(String input) {
  final name = input.trim().replaceAll(RegExp(r'\s+'), ' ');
  if (name.isEmpty) return null;
  return name.length > 60 ? name.substring(0, 60) : name;
}

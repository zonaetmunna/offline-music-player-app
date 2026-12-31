import 'package:flutter/foundation.dart';

/// A playable audio file from the device library.
@immutable
class Song {
  const new({
    required this.id,
    required this.title,
    required this.artist,
    required this.album,
    required this.uri,
    required this.duration,
    this.albumId,
    this.artistId,
    this.path,
    this.trackNumber,
    this.dateAdded,
  });

  /// MediaStore id. Stable for as long as the file stays on the device.
  final int id;
  final String title;
  final String artist;
  final String album;
  final int? albumId;
  final int? artistId;

  /// Playable URI (a `content://` URI on Android).
  final String uri;

  /// Absolute file path when the platform exposes it. Used to look for a
  /// `.lrc` file next to the song and for embedded tags.
  final String? path;
  final Duration duration;
  final int? trackNumber;
  final DateTime? dateAdded;

  @override
  bool operator ==(Object other) => other is Song && other.id == id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() => 'Song($id, $title)';
}

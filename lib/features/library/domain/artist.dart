import 'package:flutter/foundation.dart';

@immutable
class Artist {
  const new({
    required this.name,
    required this.songCount,
    required this.albumCount,
    this.coverAlbumId,
  });

  final String name;
  final int songCount;
  final int albumCount;

  /// Album whose artwork stands in for the artist.
  final int? coverAlbumId;

  @override
  bool operator ==(Object other) => other is Artist && other.name == name;

  @override
  int get hashCode => name.hashCode;
}

import 'package:flutter/foundation.dart';
import 'package:ondule/features/library/domain/album.dart';
import 'package:ondule/features/library/domain/artist.dart';
import 'package:ondule/features/library/domain/library_grouping.dart';
import 'package:ondule/features/library/domain/song.dart';

@immutable
class LibrarySnapshot {
  new(List<Song> songs)
    : songs = List.unmodifiable(songs),
      albums = List.unmodifiable(groupAlbums(songs)),
      artists = List.unmodifiable(groupArtists(songs)),
      byId = Map.unmodifiable({for (final s in songs) s.id: s});

  static final empty = LibrarySnapshot(const []);

  final List<Song> songs;
  final List<Album> albums;
  final List<Artist> artists;
  final Map<int, Song> byId;

  bool get isEmpty => songs.isEmpty;

  List<Song> songsForAlbum(int albumId) {
    final list = songs.where((s) => s.albumId == albumId).toList()
      ..sort(
        (a, b) => (a.trackNumber ?? 9999).compareTo(b.trackNumber ?? 9999),
      );
    return list;
  }

  List<Song> songsForArtist(String name) =>
      songs.where((s) => s.artist == name).toList();

  /// Resolves ids to songs, silently dropping ids that no longer exist.
  List<Song> resolve(Iterable<int> ids) => [for (final id in ids) ?byId[id]];
}

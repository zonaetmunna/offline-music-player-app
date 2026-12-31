import 'package:ondule/features/library/domain/album.dart';
import 'package:ondule/features/library/domain/artist.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/domain/text_normalize.dart';

/// Builds albums from songs, ordered by title.
List<Album> groupAlbums(List<Song> songs) {
  final grouped = <int, List<Song>>{};
  for (final song in songs) {
    final id = song.albumId;
    if (id == null) continue;
    grouped.putIfAbsent(id, () => []).add(song);
  }
  final albums = [
    for (final MapEntry(key: id, value: tracks) in grouped.entries)
      Album(
        id: id,
        title: tracks.first.album,
        artist: _dominantArtist(tracks),
        songCount: tracks.length,
        totalDuration: tracks.fold(Duration.zero, (sum, s) => sum + s.duration),
      ),
  ]..sort((a, b) => sortKey(a.title).compareTo(sortKey(b.title)));
  return albums;
}

/// Builds artists from songs, ordered by name.
List<Artist> groupArtists(List<Song> songs) {
  final grouped = <String, List<Song>>{};
  for (final song in songs) {
    grouped.putIfAbsent(song.artist, () => []).add(song);
  }
  final artists = [
    for (final MapEntry(key: name, value: tracks) in grouped.entries)
      Artist(
        name: name,
        songCount: tracks.length,
        albumCount: tracks.map((s) => s.albumId).nonNulls.toSet().length,
        coverAlbumId: tracks.map((s) => s.albumId).nonNulls.firstOrNull,
      ),
  ]..sort((a, b) => sortKey(a.name).compareTo(sortKey(b.name)));
  return artists;
}

String _dominantArtist(List<Song> tracks) {
  final counts = <String, int>{};
  for (final t in tracks) {
    counts[t.artist] = (counts[t.artist] ?? 0) + 1;
  }
  if (counts.length > 2) return 'Various artists';
  return counts.entries.reduce((a, b) => b.value > a.value ? b : a).key;
}

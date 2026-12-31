import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/domain/text_normalize.dart';

enum SongSort {
  title('Title'),
  artist('Artist'),
  album('Album'),
  dateAdded('Recently added'),
  duration('Length');

  new(this.label);
  final String label;
}

/// Returns a new list ordered by [sort]. Ties fall back to title, then id,
/// so the order is stable across rescans.
List<Song> sortSongs(
  Iterable<Song> songs,
  SongSort sort, {
  bool descending = false,
}) {
  int byTitle(Song a, Song b) {
    final c = sortKey(a.title).compareTo(sortKey(b.title));
    return c != 0 ? c : a.id.compareTo(b.id);
  }

  int primary(Song a, Song b) => switch (sort) {
    SongSort.title => 0,
    SongSort.artist => sortKey(a.artist).compareTo(sortKey(b.artist)),
    SongSort.album => sortKey(a.album).compareTo(sortKey(b.album)),
    // Newest first reads naturally for "recently added", so it is ascending
    // in this list's terms.
    SongSort.dateAdded => _newestFirst(a.dateAdded, b.dateAdded),
    SongSort.duration => a.duration.compareTo(b.duration),
  };

  final sorted = songs.toList()
    ..sort((a, b) {
      final c = primary(a, b);
      return c != 0 ? c : byTitle(a, b);
    });
  return descending ? sorted.reversed.toList() : sorted;
}

/// Newest first; songs without a date go last.
int _newestFirst(DateTime? a, DateTime? b) {
  if (a == null && b == null) return 0;
  if (a == null) return 1;
  if (b == null) return -1;
  return b.compareTo(a);
}

/// Every whitespace-separated term must appear in the title, artist or album.
/// Matching ignores case and common accents.
List<Song> searchSongs(Iterable<Song> songs, String query) {
  final terms = fold(query).split(RegExp(r'\s+')).where((t) => t.isNotEmpty);
  if (terms.isEmpty) return songs.toList();
  return songs.where((song) {
    final haystack = fold('${song.title} ${song.artist} ${song.album}');
    return terms.every(haystack.contains);
  }).toList();
}

/// Generic name filter for albums and artists.
List<T> searchByName<T>(
  Iterable<T> items,
  String query,
  String Function(T) name,
) {
  final needle = fold(query.trim());
  if (needle.isEmpty) return items.toList();
  return items.where((i) => fold(name(i)).contains(needle)).toList();
}

import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';

abstract interface class LyricsRepository {
  /// Looks on the device only: a `.lrc` next to the file, embedded tags,
  /// then the local cache of earlier online lookups.
  Future<Lyrics> findLocal(Song song);

  /// Asks LRCLIB once and caches the answer (including "not found").
  Future<Lyrics> fetchOnline(Song song);

  Future<int> clearCache();
}

class LyricsLookupException implements Exception {
  const new(this.message);
  final String message;

  @override
  String toString() => message;
}

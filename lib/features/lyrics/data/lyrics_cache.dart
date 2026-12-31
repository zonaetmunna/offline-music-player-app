import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/domain/text_normalize.dart';
import 'package:ondule/features/lyrics/data/lrclib_client.dart';
import 'package:sqflite/sqflite.dart';

/// Stores LRCLIB answers so each song is looked up at most once.
class LyricsCache {
  new(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final Database _db;
  final DateTime Function() _clock;

  /// Keyed by metadata rather than MediaStore id, so a rescan that hands out
  /// new ids does not lose cached lyrics.
  static String keyFor(Song song) =>
      '${fold(song.artist.trim())}|${fold(song.title.trim())}|'
      '${song.duration.inSeconds}';

  Future<LrclibRecord?> read(Song song) async {
    final rows = await _db.query(
      'lyrics_cache',
      where: 'cache_key = ?',
      whereArgs: [keyFor(song)],
      limit: 1,
    );
    if (rows.isEmpty) return null;
    final row = rows.first;
    return LrclibRecord(
      syncedLyrics: row['synced'] as String?,
      plainLyrics: row['plain'] as String?,
      instrumental: row['instrumental'] == 1,
    );
  }

  Future<void> write(Song song, LrclibRecord record) =>
      _db.insert('lyrics_cache', {
        'cache_key': keyFor(song),
        'synced': record.syncedLyrics,
        'plain': record.plainLyrics,
        'instrumental': record.instrumental ? 1 : 0,
        'fetched_at': _clock().millisecondsSinceEpoch,
      }, conflictAlgorithm: ConflictAlgorithm.replace);

  Future<int> clear() => _db.delete('lyrics_cache');
}

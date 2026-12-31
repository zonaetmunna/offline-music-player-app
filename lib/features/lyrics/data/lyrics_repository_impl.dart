import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/lyrics/data/local_lyrics_source.dart';
import 'package:ondule/features/lyrics/data/lrclib_client.dart';
import 'package:ondule/features/lyrics/data/lyrics_cache.dart';
import 'package:ondule/features/lyrics/domain/lrc_parser.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';
import 'package:ondule/features/lyrics/domain/lyrics_repository.dart';

class LyricsRepositoryImpl implements LyricsRepository {
  new({required this._local, required this._cache, required this._lrclib});

  final LocalLyricsSource _local;
  final LyricsCache _cache;
  final LrclibClient _lrclib;

  @override
  Future<Lyrics> findLocal(Song song) async {
    final sidecar = await _local.sidecar(song);
    if (sidecar != null) {
      final parsed = parseLyrics(sidecar, origin: LyricsOrigin.sidecarFile);
      if (parsed is! NoLyrics) return parsed;
    }
    final embedded = await _local.embedded(song);
    if (embedded != null) {
      final parsed = parseLyrics(embedded, origin: LyricsOrigin.embedded);
      if (parsed is! NoLyrics) return parsed;
    }
    final cached = await _cache.read(song);
    return cached == null ? const NoLyrics() : _fromRecord(cached);
  }

  @override
  Future<Lyrics> fetchOnline(Song song) async {
    final LrclibRecord? record;
    try {
      record = await _lrclib.get(
        trackName: song.title,
        artistName: song.artist,
        albumName: song.album,
        duration: song.duration,
      );
    } on LrclibException catch (e) {
      throw LyricsLookupException(e.message);
    }
    if (record == null) return const NoLyrics();
    await _cache.write(song, record);
    return _fromRecord(record);
  }

  @override
  Future<int> clearCache() => _cache.clear();

  Lyrics _fromRecord(LrclibRecord record) {
    if (record.instrumental) return const InstrumentalTrack();
    final synced = record.syncedLyrics;
    if (synced != null && synced.trim().isNotEmpty) {
      final parsed = parseLyrics(synced, origin: LyricsOrigin.lrclib);
      if (parsed is! NoLyrics) return parsed;
    }
    final plain = record.plainLyrics;
    if (plain != null && plain.trim().isNotEmpty) {
      return PlainLyrics(plain.trim(), origin: LyricsOrigin.lrclib);
    }
    return const NoLyrics();
  }
}

import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/lyrics/data/local_lyrics_source.dart';
import 'package:ondule/features/lyrics/data/lrclib_client.dart';
import 'package:ondule/features/lyrics/data/lyrics_cache.dart';
import 'package:ondule/features/lyrics/data/lyrics_repository_impl.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';
import 'package:ondule/features/lyrics/domain/lyrics_repository.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/fixtures.dart';
import '../../helpers/test_db.dart';

class _Local implements LocalLyricsSource {
  String? sidecarText;
  String? embeddedText;

  @override
  Future<String?> sidecar(Song song) async => sidecarText;

  @override
  Future<String?> embedded(Song song) async => embeddedText;
}

void main() {
  late Database db;
  late _Local local;
  late int requests;
  late http.Response Function() respond;

  LyricsRepositoryImpl repo() => LyricsRepositoryImpl(
    local: local,
    cache: LyricsCache(db),
    lrclib: LrclibClient(
      httpClient: MockClient((_) async {
        requests++;
        return respond();
      }),
      userAgent: 'test',
    ),
  );

  setUp(() async {
    db = await openTestDatabase();
    local = _Local();
    requests = 0;
    respond = () => http.Response('{}', 404);
  });

  tearDown(() => db.close());

  final track = sampleSongs.first;

  test('prefers a sidecar .lrc over embedded lyrics', () async {
    local
      ..sidecarText = '[00:01.00]From sidecar'
      ..embeddedText = 'From tags';
    final result = await repo().findLocal(track);
    expect(result, isA<SyncedLyrics>());
    expect((result as SyncedLyrics).origin, LyricsOrigin.sidecarFile);
  });

  test('falls back to embedded plain lyrics', () async {
    local.embeddedText = 'Just words';
    final result = await repo().findLocal(track);
    expect((result as PlainLyrics).origin, LyricsOrigin.embedded);
  });

  test('never touches the network when looking locally', () async {
    expect(await repo().findLocal(track), isA<NoLyrics>());
    expect(requests, 0);
  });

  test('fetches once from LRCLIB, then serves from the cache', () async {
    respond = () => http.Response(
      '{"syncedLyrics":"[00:02.00]Cached line","plainLyrics":"Cached line"}',
      200,
    );
    final online = await repo().fetchOnline(track);
    expect((online as SyncedLyrics).lines.single.text, 'Cached line');

    final again = await repo().findLocal(track);
    expect((again as SyncedLyrics).origin, LyricsOrigin.lrclib);
    expect(requests, 1);
  });

  test('maps instrumental records', () async {
    respond = () => http.Response('{"instrumental":true}', 200);
    expect(await repo().fetchOnline(track), isA<InstrumentalTrack>());
  });

  test('turns client failures into LyricsLookupException', () async {
    respond = () => http.Response('down', 503);
    expect(repo().fetchOnline(track), throwsA(isA<LyricsLookupException>()));
  });

  test('clearCache removes saved answers', () async {
    respond = () => http.Response('{"plainLyrics":"Words"}', 200);
    await repo().fetchOnline(track);
    expect(await repo().clearCache(), 1);
    expect(await repo().findLocal(track), isA<NoLyrics>());
  });
}

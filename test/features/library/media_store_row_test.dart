import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:ondule/features/library/data/media_store_library.dart';
import 'package:ondule/features/library/data/media_store_row.dart';
import 'package:ondule/features/library/domain/library_repository.dart';

Map<Object?, Object?> row({
  Object? title = 'Harbour Lights',
  Object? artist = 'The Tidewater Band',
  Object? album = 'Low Tide Sessions',
  int durationMs = 247000,
  int? track = 1002,
}) => {
  'id': 41,
  'title': title,
  'artist': artist,
  'artistId': 3,
  'album': album,
  'albumId': 7,
  'durationMs': durationMs,
  'track': track,
  'dateAddedSec': 1735689600,
  'displayName': 'harbour_lights.mp3',
  'path': '/storage/emulated/0/Music/harbour_lights.mp3',
  'uri': 'content://media/external/audio/media/41',
};

void main() {
  group('songFromRow', () {
    test('maps a full row', () {
      final song = songFromRow(row())!;
      expect(song.id, 41);
      expect(song.title, 'Harbour Lights');
      expect(song.albumId, 7);
      expect(song.duration, const Duration(seconds: 247));
      expect(song.trackNumber, 2, reason: 'disc 1, track 2');
      expect(song.dateAdded, DateTime.utc(2025).toLocal());
      expect(song.path, endsWith('harbour_lights.mp3'));
    });

    test('fills in unknown metadata', () {
      final song = songFromRow(
        row(title: '', artist: '<unknown>', album: null),
      )!;
      expect(song.title, 'harbour_lights');
      expect(song.artist, 'Unknown artist');
      expect(song.album, 'Unknown album');
    });

    test('skips short clips', () {
      expect(songFromRow(row(durationMs: 4000)), isNull);
    });
  });

  group('MediaStore channel', () {
    const channel = MethodChannel('test/media_store');
    final binding = TestWidgetsFlutterBinding.ensureInitialized();
    final calls = <MethodCall>[];

    setUp(() {
      calls.clear();
      binding.defaultBinaryMessenger.setMockMethodCallHandler(channel, (
        call,
      ) async {
        calls.add(call);
        return switch (call.method) {
          'songs' => [row(), row(durationMs: 3000)],
          'artwork' => Uint8List.fromList([1, 2, 3]),
          _ => null,
        };
      });
    });

    tearDown(
      () => binding.defaultBinaryMessenger.setMockMethodCallHandler(
        channel,
        null,
      ),
    );

    test('library loads songs and drops unusable rows', () async {
      final artwork = MediaStoreArtwork(channel: channel);
      final library = await MediaStoreLibrary(artwork, channel: channel).load();
      expect(library.songs.single.title, 'Harbour Lights');
      expect(library.albums.single.title, 'Low Tide Sessions');
    });

    test('artwork is cached per kind, id and size', () async {
      final artwork = MediaStoreArtwork(channel: channel);
      await artwork.load(ArtworkKind.album, 7);
      await artwork.load(ArtworkKind.album, 7);
      expect(calls.where((c) => c.method == 'artwork'), hasLength(1));
      expect(calls.single.arguments, {'kind': 'album', 'id': 7, 'size': 400});
    });
  });
}

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:ondule/core/db/app_database.dart';
import 'package:ondule/features/collections/data/sqlite_collections_repository.dart';
import 'package:ondule/features/collections/domain/playlist.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

import '../../helpers/test_db.dart';

void main() {
  late Database db;
  late SqliteCollectionsRepository repo;
  var clock = DateTime(2025, 5);

  setUp(() async {
    db = await openTestDatabase();
    repo = SqliteCollectionsRepository(db, clock: () => clock);
  });

  tearDown(() => db.close());

  group('playlists', () {
    test('create, list with counts, newest first', () async {
      final a = await repo.createPlaylist('  Morning   coffee ');
      clock = clock.add(const Duration(minutes: 1));
      final b = await repo.createPlaylist('Late night drives');
      await repo.addSongs(a, [1, 2, 3]);
      clock = clock.add(const Duration(minutes: 1));
      await repo.addSongs(b, [4]);

      final list = await repo.playlists();
      expect(list.map((p) => p.id), [b, a]);
      expect(list.last.name, 'Morning coffee');
      expect(list.last.songCount, 3);
    });

    test('rejects blank names', () {
      expect(repo.createPlaylist('   '), throwsArgumentError);
    });

    test('rename and delete (songs are removed with it)', () async {
      final id = await repo.createPlaylist('Old');
      await repo.addSongs(id, [7, 8]);
      await repo.renamePlaylist(id, 'New');
      expect((await repo.playlists()).single.name, 'New');

      await repo.deletePlaylist(id);
      expect(await repo.playlists(), isEmpty);
      final orphans = await db.query('playlist_songs');
      expect(orphans, isEmpty, reason: 'ON DELETE CASCADE');
    });

    test('addSongs skips duplicates and reports how many were new', () async {
      final id = await repo.createPlaylist('Mix');
      expect(await repo.addSongs(id, [1, 2]), 2);
      expect(await repo.addSongs(id, [2, 3, 3]), 1);
      expect(await repo.playlistSongIds(id), [1, 2, 3]);
    });

    test('removeSongAt keeps positions dense', () async {
      final id = await repo.createPlaylist('Mix');
      await repo.addSongs(id, [1, 2, 3, 4]);
      await repo.removeSongAt(id, 1);
      expect(await repo.playlistSongIds(id), [1, 3, 4]);
      final positions = await db.query(
        'playlist_songs',
        columns: ['position'],
        orderBy: 'position',
      );
      expect(positions.map((r) => r['position']), [0, 1, 2]);
    });

    test('moveSong reorders', () async {
      final id = await repo.createPlaylist('Mix');
      await repo.addSongs(id, [1, 2, 3, 4]);
      await repo.moveSong(id, 0, 2);
      expect(await repo.playlistSongIds(id), [2, 3, 1, 4]);
      await repo.moveSong(id, 3, 0);
      expect(await repo.playlistSongIds(id), [4, 2, 3, 1]);
    });
  });

  group('favourites', () {
    test('toggle on and off, newest first, idempotent', () async {
      await repo.setFavorite(1, favorite: true);
      clock = clock.add(const Duration(seconds: 1));
      await repo.setFavorite(2, favorite: true);
      await repo.setFavorite(2, favorite: true);
      expect(await repo.favoriteIds(), [2, 1]);

      await repo.setFavorite(1, favorite: false);
      expect(await repo.favoriteIds(), [2]);
    });
  });

  test('cleanPlaylistName trims, collapses spaces and caps length', () {
    expect(cleanPlaylistName('  a   b '), 'a b');
    expect(cleanPlaylistName(''), isNull);
    expect(cleanPlaylistName('x' * 80)!.length, 60);
  });

  group('migrations', () {
    test('upgrading v1 to latest keeps data and adds lyrics_cache', () async {
      sqfliteFfiInit();
      final path = '${Directory.systemTemp.createTempSync().path}/m.db';
      final v1 = await AppDatabase.open(
        factory: databaseFactoryFfi,
        path: path,
        version: 1,
      );
      await SqliteCollectionsRepository(v1).createPlaylist('Kept');
      final v1Tables = await _tables(v1);
      expect(v1Tables, isNot(contains('lyrics_cache')));
      await v1.close();

      final latest = await AppDatabase.open(
        factory: databaseFactoryFfi,
        path: path,
      );
      expect(await latest.getVersion(), 2);
      expect(await _tables(latest), contains('lyrics_cache'));
      expect(
        (await SqliteCollectionsRepository(latest).playlists()).single.name,
        'Kept',
      );
      await latest.close();
    });
  });
}

Future<List<String>> _tables(Database db) async => [
  for (final row in await db.rawQuery(
    "SELECT name FROM sqlite_master WHERE type = 'table'",
  ))
    row['name']! as String,
];

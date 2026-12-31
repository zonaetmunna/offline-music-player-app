import 'package:ondule/features/collections/domain/collections_repository.dart';
import 'package:ondule/features/collections/domain/playlist.dart';
import 'package:sqflite/sqflite.dart';

class SqliteCollectionsRepository implements CollectionsRepository {
  new(this._db, {DateTime Function()? clock}) : _clock = clock ?? DateTime.now;

  final Database _db;
  final DateTime Function() _clock;

  int get _now => _clock().millisecondsSinceEpoch;

  @override
  Future<List<Playlist>> playlists() async {
    final rows = await _db.rawQuery('''
      SELECT p.id, p.name, p.updated_at, COUNT(s.song_id) AS song_count
      FROM playlists p
      LEFT JOIN playlist_songs s ON s.playlist_id = p.id
      GROUP BY p.id
      ORDER BY p.updated_at DESC, p.id DESC
    ''');
    return [
      for (final row in rows)
        Playlist(
          id: row['id']! as int,
          name: row['name']! as String,
          songCount: row['song_count']! as int,
          updatedAt: DateTime.fromMillisecondsSinceEpoch(
            row['updated_at']! as int,
          ),
        ),
    ];
  }

  @override
  Future<List<int>> playlistSongIds(int playlistId) async {
    final rows = await _db.query(
      'playlist_songs',
      columns: ['song_id'],
      where: 'playlist_id = ?',
      whereArgs: [playlistId],
      orderBy: 'position ASC',
    );
    return [for (final row in rows) row['song_id']! as int];
  }

  @override
  Future<int> createPlaylist(String name) async {
    final clean = _requireName(name);
    return await _db.insert('playlists', {
      'name': clean,
      'created_at': _now,
      'updated_at': _now,
    });
  }

  @override
  Future<void> renamePlaylist(int playlistId, String name) async {
    await _db.update(
      'playlists',
      {'name': _requireName(name), 'updated_at': _now},
      where: 'id = ?',
      whereArgs: [playlistId],
    );
  }

  @override
  Future<void> deletePlaylist(int playlistId) async {
    await _db.delete('playlists', where: 'id = ?', whereArgs: [playlistId]);
  }

  @override
  Future<int> addSongs(int playlistId, List<int> songIds) async {
    final existing = await playlistSongIds(playlistId);
    final fresh = <int>[];
    for (final id in songIds) {
      if (!existing.contains(id) && !fresh.contains(id)) fresh.add(id);
    }
    if (fresh.isEmpty) return 0;
    await _rewrite(playlistId, [...existing, ...fresh]);
    return fresh.length;
  }

  @override
  Future<void> removeSongAt(int playlistId, int position) async {
    final ids = await playlistSongIds(playlistId);
    RangeError.checkValidIndex(position, ids, 'position');
    await _rewrite(playlistId, ids..removeAt(position));
  }

  @override
  Future<void> moveSong(int playlistId, int from, int to) async {
    final ids = await playlistSongIds(playlistId);
    RangeError.checkValidIndex(from, ids, 'from');
    RangeError.checkValidIndex(to, ids, 'to');
    if (from == to) return;
    final id = ids.removeAt(from);
    await _rewrite(playlistId, ids..insert(to, id));
  }

  @override
  Future<List<int>> favoriteIds() async {
    final rows = await _db.query(
      'favorites',
      columns: ['song_id'],
      orderBy: 'added_at DESC, rowid DESC',
    );
    return [for (final row in rows) row['song_id']! as int];
  }

  @override
  Future<void> setFavorite(int songId, {required bool favorite}) async {
    if (favorite) {
      await _db.insert('favorites', {
        'song_id': songId,
        'added_at': _now,
      }, conflictAlgorithm: ConflictAlgorithm.ignore);
    } else {
      await _db.delete('favorites', where: 'song_id = ?', whereArgs: [songId]);
    }
  }

  /// Positions are dense (0..n-1); rewriting keeps them that way.
  Future<void> _rewrite(int playlistId, List<int> songIds) =>
      _db.transaction((txn) async {
        await txn.delete(
          'playlist_songs',
          where: 'playlist_id = ?',
          whereArgs: [playlistId],
        );
        final batch = txn.batch();
        for (final (position, songId) in songIds.indexed) {
          batch.insert('playlist_songs', {
            'playlist_id': playlistId,
            'position': position,
            'song_id': songId,
          });
        }
        batch.update(
          'playlists',
          {'updated_at': _now},
          where: 'id = ?',
          whereArgs: [playlistId],
        );
        await batch.commit(noResult: true);
      });

  String _requireName(String name) {
    final clean = cleanPlaylistName(name);
    if (clean == null) throw ArgumentError.value(name, 'name', 'is empty');
    return clean;
  }
}

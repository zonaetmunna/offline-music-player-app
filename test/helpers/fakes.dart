import 'dart:async';
import 'dart:math';
import 'dart:typed_data';

import 'package:ondule/features/collections/domain/collections_repository.dart';
import 'package:ondule/features/collections/domain/playlist.dart';
import 'package:ondule/features/library/domain/library_repository.dart';
import 'package:ondule/features/library/domain/library_snapshot.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';
import 'package:ondule/features/lyrics/domain/lyrics_repository.dart';
import 'package:ondule/features/permission/domain/audio_access.dart';
import 'package:ondule/features/player/domain/playback_queue.dart';
import 'package:ondule/features/player/domain/playback_snapshot.dart';
import 'package:ondule/features/player/domain/player_engine.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';
import 'package:ondule/features/player/domain/saved_playback.dart';

class FakeLibraryRepository implements LibraryRepository {
  new(this.songs);

  List<Song> songs;
  int loads = 0;

  @override
  Future<LibrarySnapshot> load() async {
    loads++;
    return LibrarySnapshot(songs);
  }

  @override
  Future<LibrarySnapshot> rescan() => load();
}

class FakeArtworkSource implements ArtworkSource {
  @override
  Future<Uint8List?> load(ArtworkKind kind, int id, {int size = 400}) async =>
      null;
}

class FakePermissionGateway implements AudioPermissionGateway {
  new(this.current, {this.onRequest = AudioAccess.granted});

  AudioAccess current;
  AudioAccess onRequest;
  int requests = 0;
  int settingsOpened = 0;

  @override
  Future<AudioAccess> status() async => current;

  @override
  Future<AudioAccess> request() async {
    requests++;
    return current = onRequest;
  }

  @override
  Future<bool> openSystemSettings() async {
    settingsOpened++;
    return true;
  }
}

/// In-memory engine that applies the same queue rules as production.
class FakePlayerEngine implements PlayerEngine {
  final _changes = StreamController<PlaybackSnapshot>.broadcast();
  final _positions = StreamController<Duration>.broadcast();
  PlaybackSnapshot _snapshot = PlaybackSnapshot.idle;
  Duration _position = Duration.zero;
  final calls = <String>[];

  void _set(PlaybackSnapshot next) {
    _snapshot = next;
    _changes.add(next);
  }

  void emitPosition(Duration position) {
    _position = position;
    _positions.add(position);
  }

  @override
  Stream<PlaybackSnapshot> get snapshots async* {
    yield _snapshot;
    yield* _changes.stream;
  }

  @override
  PlaybackSnapshot get snapshot => _snapshot;

  @override
  Stream<Duration> get positionStream async* {
    yield _position;
    yield* _positions.stream;
  }

  @override
  Duration get position => _position;

  @override
  Future<void> playQueue(
    List<Song> songs, {
    int startIndex = 0,
    bool shuffle = false,
  }) async {
    calls.add('playQueue:$startIndex');
    _set(
      PlaybackSnapshot(
        queue: PlaybackQueue.start(songs, startIndex: startIndex),
        isPlaying: true,
      ),
    );
  }

  @override
  Future<void> restore(RestoredPlayback playback) async {
    calls.add('restore');
    _set(
      PlaybackSnapshot(
        queue: PlaybackQueue(
          tracks: playback.tracks,
          index: playback.index,
          repeat: playback.repeat,
        ),
      ),
    );
    emitPosition(playback.position);
  }

  /// Loads a queue without playing, for screen tests.
  void load(List<Song> songs, {int index = 0}) => _set(
    PlaybackSnapshot(queue: PlaybackQueue.start(songs, startIndex: index)),
  );

  @override
  Future<void> play() async {
    calls.add('play');
    _set(_snapshot.copyWith(isPlaying: true));
  }

  @override
  Future<void> pause() async {
    calls.add('pause');
    _set(_snapshot.copyWith(isPlaying: false));
  }

  @override
  Future<void> seek(Duration position) async {
    calls.add('seek:${position.inMilliseconds}');
    emitPosition(position);
  }

  @override
  Future<void> skipToNext() async {
    calls.add('next');
    final next = _snapshot.queue.nextIndex(userInitiated: true);
    if (next != null) {
      _set(_snapshot.copyWith(queue: _snapshot.queue.jumpTo(next)));
    }
  }

  @override
  Future<void> skipToPrevious() async {
    calls.add('previous');
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    calls.add('jump:$index');
    _set(_snapshot.copyWith(queue: _snapshot.queue.jumpTo(index)));
  }

  @override
  Future<void> setShuffle({required bool enabled}) async {
    calls.add('shuffle:$enabled');
    final q = _snapshot.queue;
    _set(
      _snapshot.copyWith(
        queue: enabled ? q.shuffled(_FixedRandom()) : q.unshuffled(),
      ),
    );
  }

  @override
  Future<void> setRepeat(QueueRepeat mode) async {
    calls.add('repeat:${mode.name}');
    _set(_snapshot.copyWith(queue: _snapshot.queue.withRepeat(mode)));
  }

  @override
  Future<void> playNext(Song song) async {
    calls.add('playNext:${song.id}');
    _set(_snapshot.copyWith(queue: _snapshot.queue.insertNext(song)));
  }

  @override
  Future<void> addToQueue(Song song) async {
    calls.add('add:${song.id}');
    _set(_snapshot.copyWith(queue: _snapshot.queue.append(song)));
  }

  @override
  Future<void> moveQueueItem(int from, int to) async {
    calls.add('move:$from:$to');
    _set(_snapshot.copyWith(queue: _snapshot.queue.move(from, to)));
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    calls.add('remove:$index');
    _set(_snapshot.copyWith(queue: _snapshot.queue.removeAt(index)));
  }
}

class _FixedRandom implements Random {
  @override
  bool nextBool() => false;

  @override
  double nextDouble() => 0;

  @override
  int nextInt(int max) => 0;
}

class FakeLyricsRepository implements LyricsRepository {
  new({this.local = const NoLyrics(), this.online});

  Lyrics local;
  Lyrics? online;
  Exception? onlineError;
  int onlineCalls = 0;

  @override
  Future<Lyrics> findLocal(Song song) async => local;

  @override
  Future<Lyrics> fetchOnline(Song song) async {
    onlineCalls++;
    if (onlineError case final error?) throw error;
    return online ?? const NoLyrics();
  }

  @override
  Future<int> clearCache() async => 0;
}

class MemoryCollectionsRepository implements CollectionsRepository {
  final _playlists = <int, (String, List<int>)>{};
  final _favorites = <int>[];
  int _nextId = 1;

  @override
  Future<List<Playlist>> playlists() async => [
    for (final MapEntry(key: id, value: (name, songs)) in _playlists.entries)
      Playlist(
        id: id,
        name: name,
        songCount: songs.length,
        updatedAt: DateTime(2025),
      ),
  ];

  @override
  Future<List<int>> playlistSongIds(int playlistId) async => [
    ..._playlists[playlistId]!.$2,
  ];

  @override
  Future<int> createPlaylist(String name) async {
    final id = _nextId++;
    _playlists[id] = (name, []);
    return id;
  }

  @override
  Future<void> renamePlaylist(int playlistId, String name) async {
    _playlists[playlistId] = (name, _playlists[playlistId]!.$2);
  }

  @override
  Future<void> deletePlaylist(int playlistId) async =>
      _playlists.remove(playlistId);

  @override
  Future<int> addSongs(int playlistId, List<int> songIds) async {
    final songs = _playlists[playlistId]!.$2;
    final fresh = songIds.where((id) => !songs.contains(id)).toList();
    songs.addAll(fresh);
    return fresh.length;
  }

  @override
  Future<void> removeSongAt(int playlistId, int position) async =>
      _playlists[playlistId]!.$2.removeAt(position);

  @override
  Future<void> moveSong(int playlistId, int from, int to) async {
    final songs = _playlists[playlistId]!.$2;
    songs.insert(to, songs.removeAt(from));
  }

  @override
  Future<List<int>> favoriteIds() async => [..._favorites];

  @override
  Future<void> setFavorite(int songId, {required bool favorite}) async {
    _favorites.remove(songId);
    if (favorite) _favorites.insert(0, songId);
  }
}

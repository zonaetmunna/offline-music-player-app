import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/player/domain/player_engine.dart';

/// UI-facing playback commands. Keeps widgets free of engine details.
class PlayerController {
  const new(this._engine);

  final PlayerEngine _engine;

  Future<void> playSongs(List<Song> songs, {int startIndex = 0}) =>
      _engine.playQueue(songs, startIndex: startIndex);

  Future<void> shuffleAll(List<Song> songs) {
    if (songs.isEmpty) return Future.value();
    final start = DateTime.now().microsecond % songs.length;
    return _engine.playQueue(songs, startIndex: start, shuffle: true);
  }

  Future<void> togglePlay() =>
      _engine.snapshot.isPlaying ? _engine.pause() : _engine.play();

  Future<void> next() => _engine.skipToNext();

  Future<void> previous() => _engine.skipToPrevious();

  Future<void> seek(Duration position) => _engine.seek(position);

  Future<void> toggleShuffle() =>
      _engine.setShuffle(enabled: !_engine.snapshot.queue.isShuffled);

  Future<void> cycleRepeat() =>
      _engine.setRepeat(_engine.snapshot.queue.repeat.next);

  Future<void> playNext(Song song) => _engine.playNext(song);

  Future<void> addToQueue(Song song) => _engine.addToQueue(song);

  Future<void> jumpTo(int index) => _engine.skipToQueueItem(index);

  Future<void> move(int from, int to) => _engine.moveQueueItem(from, to);

  Future<void> remove(int index) => _engine.removeQueueItemAt(index);
}

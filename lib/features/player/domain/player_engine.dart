import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/player/domain/playback_snapshot.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';
import 'package:ondule/features/player/domain/saved_playback.dart';

/// What the app needs from the audio layer. The production implementation
/// wraps just_audio + audio_service; widget tests use a fake.
abstract interface class PlayerEngine {
  /// Emits the current snapshot on listen, then every change.
  Stream<PlaybackSnapshot> get snapshots;
  PlaybackSnapshot get snapshot;

  Stream<Duration> get positionStream;
  Duration get position;

  Future<void> playQueue(
    List<Song> songs, {
    int startIndex = 0,
    bool shuffle = false,
  });

  /// Loads a saved queue without starting playback.
  Future<void> restore(RestoredPlayback playback);

  Future<void> play();
  Future<void> pause();
  Future<void> seek(Duration position);
  Future<void> skipToNext();
  Future<void> skipToPrevious();
  Future<void> skipToQueueItem(int index);
  Future<void> setShuffle({required bool enabled});
  Future<void> setRepeat(QueueRepeat mode);
  Future<void> playNext(Song song);
  Future<void> addToQueue(Song song);
  Future<void> moveQueueItem(int from, int to);
  Future<void> removeQueueItemAt(int index);
}

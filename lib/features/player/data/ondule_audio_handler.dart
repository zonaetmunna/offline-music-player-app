import 'dart:async';
import 'dart:math';

import 'package:audio_service/audio_service.dart';
import 'package:just_audio/just_audio.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/player/data/media_item_mapper.dart';
import 'package:ondule/features/player/domain/playback_queue.dart';
import 'package:ondule/features/player/domain/playback_snapshot.dart';
import 'package:ondule/features/player/domain/player_engine.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';
import 'package:ondule/features/player/domain/saved_playback.dart';

typedef ArtUriResolver = Future<Uri?> Function(Song song);

/// Bridges just_audio (decoding) and audio_service (media session,
/// notification, lock screen, headset buttons). Queue rules live in the
/// pure [PlaybackQueue]; this class only loads one song at a time.
class OnduleAudioHandler extends BaseAudioHandler
    with SeekHandler
    implements PlayerEngine {
  new({
    required this._player,
    required this._memory,
    this._artUri,
    Random? random,
  }) : _random = random ?? Random() {
    _subscriptions
      ..add(_player.playerStateStream.listen(_onPlayerState))
      ..add(
        _player.durationStream.listen(
          (d) =>
              _emit(_snapshot.copyWith(duration: d, clearDuration: d == null)),
        ),
      )
      ..add(
        _player.playbackEventStream.listen(
          (_) => _broadcastState(),
          onError: (Object _, StackTrace _) => _broadcastState(),
        ),
      );
  }

  static const _restartThreshold = Duration(seconds: 3);
  static const _saveInterval = Duration(seconds: 10);

  final AudioPlayer _player;
  final PlaybackMemory _memory;
  final ArtUriResolver? _artUri;
  final Random _random;
  final _changes = StreamController<PlaybackSnapshot>.broadcast();
  final _subscriptions = <StreamSubscription<Object?>>[];
  PlaybackSnapshot _snapshot = PlaybackSnapshot.idle;
  Timer? _saveTimer;
  bool _advancing = false;
  int _failedLoads = 0;

  PlaybackQueue get _queue => _snapshot.queue;

  // ---------------------------------------------------------------------------
  // PlayerEngine: state

  @override
  Stream<PlaybackSnapshot> get snapshots async* {
    yield _snapshot;
    yield* _changes.stream;
  }

  @override
  PlaybackSnapshot get snapshot => _snapshot;

  @override
  Stream<Duration> get positionStream => _player.positionStream;

  @override
  Duration get position => _player.position;

  // ---------------------------------------------------------------------------
  // PlayerEngine: commands

  @override
  Future<void> playQueue(
    List<Song> songs, {
    int startIndex = 0,
    bool shuffle = false,
  }) async {
    if (songs.isEmpty) return;
    _setQueue(
      PlaybackQueue.start(
        songs,
        startIndex: startIndex,
        shuffle: shuffle,
        repeat: _queue.repeat,
        random: _random,
      ),
    );
    await _load(play: true);
  }

  @override
  Future<void> restore(RestoredPlayback playback) async {
    if (playback.tracks.isEmpty) return;
    _setQueue(
      PlaybackQueue(
        tracks: List.unmodifiable(playback.tracks),
        index: playback.index.clamp(0, playback.tracks.length - 1),
        repeat: playback.repeat,
        original: playback.original,
      ),
    );
    await _load(play: false, position: playback.position);
  }

  @override
  Future<void> play() async {
    if (_queue.isEmpty) return;
    switch (_player.processingState) {
      case ProcessingState.idle:
        await _load(play: true, position: _player.position);
        return;
      case ProcessingState.completed:
        await _player.seek(Duration.zero);
      case ProcessingState.loading:
      case ProcessingState.buffering:
      case ProcessingState.ready:
        break;
    }
    unawaited(_player.play());
  }

  @override
  Future<void> pause() async {
    await _player.pause();
    await _persist();
  }

  @override
  Future<void> seek(Duration position) async {
    await _player.seek(position);
    _broadcastState();
  }

  @override
  Future<void> stop() async {
    await _player.stop();
    await _persist();
    await super.stop();
  }

  @override
  Future<void> skipToNext() async {
    final next = _queue.nextIndex(userInitiated: true);
    if (next == null) return;
    _setQueue(_queue.jumpTo(next));
    await _load(play: _player.playing);
  }

  @override
  Future<void> skipToPrevious() async {
    final previous = _queue.previousIndex();
    if (_player.position > _restartThreshold || previous == null) {
      await seek(Duration.zero);
      return;
    }
    _setQueue(_queue.jumpTo(previous));
    await _load(play: _player.playing);
  }

  @override
  Future<void> skipToQueueItem(int index) async {
    if (index < 0 || index >= _queue.length) return;
    _setQueue(_queue.jumpTo(index));
    await _load(play: true);
  }

  @override
  Future<void> setShuffle({required bool enabled}) async {
    if (!enabled && !_queue.isShuffled) return;
    _setQueue(enabled ? _queue.shuffled(_random) : _queue.unshuffled());
    await _persist();
  }

  @override
  Future<void> setRepeat(QueueRepeat mode) async {
    _setQueue(_queue.withRepeat(mode));
    await _persist();
  }

  @override
  Future<void> playNext(Song song) async {
    final wasEmpty = _queue.isEmpty;
    _setQueue(_queue.insertNext(song));
    if (wasEmpty) await _load(play: true);
  }

  @override
  Future<void> addToQueue(Song song) async {
    final wasEmpty = _queue.isEmpty;
    _setQueue(_queue.append(song));
    if (wasEmpty) await _load(play: true);
  }

  @override
  Future<void> moveQueueItem(int from, int to) async {
    _setQueue(_queue.move(from, to));
    await _persist();
  }

  @override
  Future<void> removeQueueItemAt(int index) async {
    if (index < 0 || index >= _queue.length) return;
    final removingCurrent = index == _queue.index;
    final wasPlaying = _player.playing;
    _setQueue(_queue.removeAt(index));
    if (_queue.isEmpty) {
      await _player.stop();
      mediaItem.add(null);
      await _memory.clear();
    } else if (removingCurrent) {
      await _load(play: wasPlaying);
    } else {
      await _persist();
    }
  }

  // ---------------------------------------------------------------------------
  // audio_service callbacks from the notification, Bluetooth and Android Auto

  @override
  Future<void> setShuffleMode(AudioServiceShuffleMode shuffleMode) =>
      setShuffle(enabled: shuffleMode != AudioServiceShuffleMode.none);

  @override
  Future<void> setRepeatMode(AudioServiceRepeatMode repeatMode) =>
      setRepeat(fromServiceRepeat(repeatMode));

  // ---------------------------------------------------------------------------
  // internals

  Future<void> _load({required bool play, Duration? position}) async {
    final song = _queue.current;
    if (song == null) return;
    mediaItem.add(songToMediaItem(song));
    try {
      await _player.setAudioSource(
        AudioSource.uri(Uri.parse(song.uri)),
        initialPosition: position ?? Duration.zero,
      );
      _failedLoads = 0;
    } on PlayerInterruptedException {
      return;
    } on PlayerException {
      await _skipUnplayable(play: play);
      return;
    }
    if (play) unawaited(_player.play());
    unawaited(_attachArtwork(song));
    await _persist();
  }

  /// A file can vanish or be corrupt. Move on instead of getting stuck, but
  /// give up after trying every track once.
  Future<void> _skipUnplayable({required bool play}) async {
    _failedLoads++;
    final next = _queue.nextIndex(userInitiated: true);
    if (next == null || _failedLoads >= _queue.length) {
      _failedLoads = 0;
      await _player.stop();
      return;
    }
    _setQueue(_queue.jumpTo(next));
    await _load(play: play);
  }

  Future<void> _attachArtwork(Song song) async {
    final resolver = _artUri;
    if (resolver == null) return;
    final uri = await resolver(song);
    if (uri != null && _queue.current?.id == song.id) {
      mediaItem.add(songToMediaItem(song, artUri: uri));
    }
  }

  void _onPlayerState(PlayerState state) {
    final completed = state.processingState == ProcessingState.completed;
    _emit(
      _snapshot.copyWith(
        isPlaying: state.playing && !completed,
        isBuffering:
            state.processingState == ProcessingState.loading ||
            state.processingState == ProcessingState.buffering,
      ),
    );
    _toggleSaveTimer(running: state.playing && !completed);
    if (completed && !_advancing) unawaited(_onCompleted());
  }

  Future<void> _onCompleted() async {
    _advancing = true;
    try {
      final next = _queue.nextIndex();
      if (next == null) {
        await _player.pause();
        await _player.seek(Duration.zero);
        await _persist();
      } else if (next == _queue.index) {
        await _player.seek(Duration.zero);
        unawaited(_player.play());
      } else {
        _setQueue(_queue.jumpTo(next));
        await _load(play: true);
      }
    } finally {
      _advancing = false;
    }
  }

  void _setQueue(PlaybackQueue next) {
    final songChanged = next.current?.id != _queue.current?.id;
    _emit(_snapshot.copyWith(queue: next, clearDuration: songChanged));
    queue.add([for (final song in next.tracks) songToMediaItem(song)]);
    _broadcastState();
  }

  void _emit(PlaybackSnapshot next) {
    _snapshot = next;
    if (!_changes.isClosed) _changes.add(next);
  }

  void _broadcastState() {
    final playing = _player.playing;
    playbackState.add(
      playbackState.value.copyWith(
        controls: [
          MediaControl.skipToPrevious,
          if (playing) MediaControl.pause else MediaControl.play,
          MediaControl.skipToNext,
        ],
        systemActions: const {
          MediaAction.seek,
          MediaAction.seekForward,
          MediaAction.seekBackward,
          MediaAction.skipToQueueItem,
          MediaAction.setShuffleMode,
          MediaAction.setRepeatMode,
        },
        androidCompactActionIndices: const [0, 1, 2],
        processingState: switch (_player.processingState) {
          ProcessingState.idle => AudioProcessingState.idle,
          ProcessingState.loading => AudioProcessingState.loading,
          ProcessingState.buffering => AudioProcessingState.buffering,
          ProcessingState.ready => AudioProcessingState.ready,
          ProcessingState.completed => AudioProcessingState.completed,
        },
        playing: playing,
        updatePosition: _player.position,
        bufferedPosition: _player.bufferedPosition,
        speed: _player.speed,
        queueIndex: _queue.isEmpty ? null : _queue.index,
        repeatMode: toServiceRepeat(_queue.repeat),
        shuffleMode: _queue.isShuffled
            ? AudioServiceShuffleMode.all
            : AudioServiceShuffleMode.none,
      ),
    );
  }

  void _toggleSaveTimer({required bool running}) {
    if (running && _saveTimer == null) {
      _saveTimer = Timer.periodic(_saveInterval, (_) => unawaited(_persist()));
    } else if (!running) {
      _saveTimer?.cancel();
      _saveTimer = null;
    }
  }

  Future<void> _persist() async {
    if (_queue.isEmpty) return;
    await _memory.write(
      SavedPlayback(
        trackIds: [for (final s in _queue.tracks) s.id],
        originalIds: _queue.original?.map((s) => s.id).toList(),
        index: _queue.index,
        position: _player.position,
        repeat: _queue.repeat,
      ),
    );
  }

  Future<void> dispose() async {
    _saveTimer?.cancel();
    for (final s in _subscriptions) {
      await s.cancel();
    }
    await _changes.close();
    await _player.dispose();
  }
}

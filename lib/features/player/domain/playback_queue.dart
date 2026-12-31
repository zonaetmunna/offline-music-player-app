import 'dart:math';

import 'package:flutter/foundation.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';

/// Immutable play queue. Pure logic: no audio, no platform code.
///
/// [tracks] is the order songs will actually play in. When shuffle is on,
/// [original] keeps the order from before shuffling so it can be restored.
@immutable
class PlaybackQueue {
  const new({
    this.tracks = const [],
    this.index = 0,
    this.repeat = QueueRepeat.off,
    this.original,
  });

  /// Starts a new queue. With [shuffle], the chosen song plays first and the
  /// rest follow in random order.
  factory start(
    List<Song> songs, {
    int startIndex = 0,
    bool shuffle = false,
    QueueRepeat repeat = QueueRepeat.off,
    Random? random,
  }) {
    if (songs.isEmpty) return PlaybackQueue(repeat: repeat);
    final queue = PlaybackQueue(
      tracks: List.unmodifiable(songs),
      index: startIndex.clamp(0, songs.length - 1),
      repeat: repeat,
    );
    return shuffle ? queue.shuffled(random ?? Random()) : queue;
  }

  static const empty = PlaybackQueue();

  final List<Song> tracks;
  final int index;
  final QueueRepeat repeat;
  final List<Song>? original;

  bool get isEmpty => tracks.isEmpty;
  bool get isShuffled => original != null;
  int get length => tracks.length;
  Song? get current => tracks.isEmpty ? null : tracks[index];
  List<Song> get upNext =>
      tracks.isEmpty ? const [] : tracks.sublist(index + 1);

  /// Index to play after the current song, or null when playback should stop.
  ///
  /// When the song ends by itself and repeat is [QueueRepeat.one], the same
  /// song plays again. A skip pressed by the user always moves on, wrapping
  /// around unless repeat is off.
  int? nextIndex({bool userInitiated = false}) {
    if (tracks.isEmpty) return null;
    if (repeat == QueueRepeat.one && !userInitiated) return index;
    if (index + 1 < tracks.length) return index + 1;
    return repeat == QueueRepeat.off ? null : 0;
  }

  int? previousIndex() {
    if (tracks.isEmpty) return null;
    if (index > 0) return index - 1;
    return repeat == QueueRepeat.off ? null : tracks.length - 1;
  }

  PlaybackQueue jumpTo(int newIndex) {
    RangeError.checkValidIndex(newIndex, tracks, 'newIndex');
    return _copy(index: newIndex);
  }

  PlaybackQueue withRepeat(QueueRepeat mode) => _copy(repeat: mode);

  /// Keeps the current song in place as the first track and randomises the
  /// rest. Calling it again on a shuffled queue reshuffles.
  PlaybackQueue shuffled(Random random) {
    if (tracks.isEmpty) return this;
    final current = tracks[index];
    final rest = [...tracks]
      ..removeAt(index)
      ..shuffle(random);
    return PlaybackQueue(
      tracks: List.unmodifiable([current, ...rest]),
      repeat: repeat,
      original: original ?? tracks,
    );
  }

  /// Restores the order from before shuffling, keeping the current song.
  PlaybackQueue unshuffled() {
    final before = original;
    if (before == null) return this;
    final current = this.current;
    final restoredIndex = current == null ? 0 : before.indexOf(current);
    return PlaybackQueue(
      tracks: before,
      index: restoredIndex < 0 ? 0 : restoredIndex,
      repeat: repeat,
    );
  }

  /// Puts [song] straight after the current one.
  PlaybackQueue insertNext(Song song) {
    if (tracks.isEmpty) return PlaybackQueue(tracks: [song], repeat: repeat);
    final position = index + 1;
    return _copy(
      tracks: [...tracks]..insert(position, song),
      original: original == null ? null : _insertAfterCurrent(original!, song),
    );
  }

  /// Adds [song] to the end of the queue.
  PlaybackQueue append(Song song) {
    if (tracks.isEmpty) return PlaybackQueue(tracks: [song], repeat: repeat);
    return _copy(
      tracks: [...tracks, song],
      original: original == null ? null : [...original!, song],
    );
  }

  /// Removes the track at [position]. Removing the current track makes the
  /// following one current (or the new last one at the end of the queue).
  PlaybackQueue removeAt(int position) {
    RangeError.checkValidIndex(position, tracks, 'position');
    final removed = tracks[position];
    final next = [...tracks]..removeAt(position);
    if (next.isEmpty) return PlaybackQueue(repeat: repeat);
    var newIndex = index;
    if (position < index || (position == index && index >= next.length)) {
      newIndex = index - 1;
    }
    List<Song>? newOriginal;
    if (original != null) {
      newOriginal = [...original!];
      final at = newOriginal.indexOf(removed);
      if (at >= 0) newOriginal.removeAt(at);
    }
    return PlaybackQueue(
      tracks: List.unmodifiable(next),
      index: newIndex.clamp(0, next.length - 1),
      repeat: repeat,
      original: newOriginal,
    );
  }

  /// Moves a track from [from] to [to], where [to] is the final position of
  /// the track. The current song keeps playing.
  PlaybackQueue move(int from, int to) {
    RangeError.checkValidIndex(from, tracks, 'from');
    RangeError.checkValidIndex(to, tracks, 'to');
    if (from == to) return this;
    final reordered = [...tracks];
    final song = reordered.removeAt(from);
    reordered.insert(to, song);
    var newIndex = index;
    if (from == index) {
      newIndex = to;
    } else if (from < index && to >= index) {
      newIndex = index - 1;
    } else if (from > index && to <= index) {
      newIndex = index + 1;
    }
    return _copy(tracks: reordered, index: newIndex);
  }

  List<Song> _insertAfterCurrent(List<Song> list, Song song) {
    final current = this.current;
    final at = current == null ? -1 : list.indexOf(current);
    return [...list]..insert(at + 1, song);
  }

  PlaybackQueue _copy({
    List<Song>? tracks,
    int? index,
    QueueRepeat? repeat,
    List<Song>? original,
  }) => PlaybackQueue(
    tracks: tracks == null ? this.tracks : List.unmodifiable(tracks),
    index: index ?? this.index,
    repeat: repeat ?? this.repeat,
    original: original ?? this.original,
  );
}

import 'package:flutter/foundation.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/player/domain/playback_queue.dart';

@immutable
class PlaybackSnapshot {
  const new({
    this.queue = PlaybackQueue.empty,
    this.isPlaying = false,
    this.isBuffering = false,
    this.duration,
  });

  static const idle = PlaybackSnapshot();

  final PlaybackQueue queue;
  final bool isPlaying;
  final bool isBuffering;

  /// Length reported by the decoder; falls back to the library value.
  final Duration? duration;

  Song? get current => queue.current;

  Duration get effectiveDuration =>
      duration ?? current?.duration ?? Duration.zero;

  PlaybackSnapshot copyWith({
    PlaybackQueue? queue,
    bool? isPlaying,
    bool? isBuffering,
    Duration? duration,
    bool clearDuration = false,
  }) => PlaybackSnapshot(
    queue: queue ?? this.queue,
    isPlaying: isPlaying ?? this.isPlaying,
    isBuffering: isBuffering ?? this.isBuffering,
    duration: clearDuration ? null : (duration ?? this.duration),
  );
}

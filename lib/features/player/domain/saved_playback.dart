import 'package:flutter/foundation.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';

/// What is persisted between launches: ids only, resolved against the
/// library on the next start.
@immutable
class SavedPlayback {
  const new({
    required this.trackIds,
    required this.index,
    required this.position,
    this.originalIds,
    this.repeat = QueueRepeat.off,
  });

  final List<int> trackIds;
  final List<int>? originalIds;
  final int index;
  final Duration position;
  final QueueRepeat repeat;
}

/// A [SavedPlayback] resolved to songs that still exist.
@immutable
class RestoredPlayback {
  const new({
    required this.tracks,
    required this.index,
    required this.position,
    this.original,
    this.repeat = QueueRepeat.off,
  });

  final List<Song> tracks;
  final List<Song>? original;
  final int index;
  final Duration position;
  final QueueRepeat repeat;
}

abstract interface class PlaybackMemory {
  SavedPlayback? read();
  Future<void> write(SavedPlayback playback);
  Future<void> clear();
}

import 'package:flutter_test/flutter_test.dart';
import 'package:ondule/core/storage/key_value_store.dart';
import 'package:ondule/features/library/domain/library_snapshot.dart';
import 'package:ondule/features/player/data/prefs_playback_memory.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';
import 'package:ondule/features/player/domain/resume.dart';
import 'package:ondule/features/player/domain/saved_playback.dart';

import '../../helpers/fixtures.dart';

void main() {
  final library = LibrarySnapshot(sampleSongs);

  group('PrefsPlaybackMemory', () {
    test('round-trips a saved queue', () async {
      final memory = PrefsPlaybackMemory(MemoryKeyValueStore());
      await memory.write(
        const SavedPlayback(
          trackIds: [3, 1, 2],
          originalIds: [1, 2, 3],
          index: 1,
          position: Duration(seconds: 42),
          repeat: QueueRepeat.all,
        ),
      );
      final read = memory.read()!;
      expect(read.trackIds, [3, 1, 2]);
      expect(read.originalIds, [1, 2, 3]);
      expect(read.index, 1);
      expect(read.position, const Duration(seconds: 42));
      expect(read.repeat, QueueRepeat.all);
    });

    test('reads nothing when empty or cleared', () async {
      final memory = PrefsPlaybackMemory(MemoryKeyValueStore());
      expect(memory.read(), isNull);
      await memory.write(
        const SavedPlayback(trackIds: [1], index: 0, position: Duration.zero),
      );
      await memory.clear();
      expect(memory.read(), isNull);
    });
  });

  group('resolveSavedPlayback', () {
    test('restores song and position', () {
      final restored = resolveSavedPlayback(
        const SavedPlayback(
          trackIds: [2, 4, 5],
          index: 1,
          position: Duration(seconds: 80),
        ),
        library,
      )!;
      expect([for (final s in restored.tracks) s.id], [2, 4, 5]);
      expect(restored.index, 1);
      expect(restored.position, const Duration(seconds: 80));
    });

    test('drops deleted songs and keeps pointing at the same song', () {
      final restored = resolveSavedPlayback(
        const SavedPlayback(
          trackIds: [99, 2, 4],
          index: 2,
          position: Duration(seconds: 10),
        ),
        library,
      )!;
      expect(restored.tracks.first.id, 2);
      expect(restored.tracks[restored.index].id, 4);
    });

    test('starts over when the current song is gone', () {
      final restored = resolveSavedPlayback(
        const SavedPlayback(
          trackIds: [2, 99],
          index: 1,
          position: Duration(seconds: 10),
        ),
        library,
      )!;
      expect(restored.index, 0);
      expect(restored.position, Duration.zero);
    });

    test('returns null when nothing survives', () {
      expect(
        resolveSavedPlayback(
          const SavedPlayback(
            trackIds: [98, 99],
            index: 0,
            position: Duration.zero,
          ),
          library,
        ),
        isNull,
      );
    });
  });
}

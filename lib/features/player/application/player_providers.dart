import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/player/application/player_controller.dart';
import 'package:ondule/features/player/domain/playback_snapshot.dart';
import 'package:ondule/features/player/domain/player_engine.dart';
import 'package:ondule/features/player/domain/resume.dart';
import 'package:ondule/features/player/domain/saved_playback.dart';

final playerEngineProvider = Provider<PlayerEngine>(
  (ref) => throw UnimplementedError('playerEngineProvider not bound'),
);

final playbackMemoryProvider = Provider<PlaybackMemory>(
  (ref) => throw UnimplementedError('playbackMemoryProvider not bound'),
);

final playbackProvider = StreamProvider<PlaybackSnapshot>(
  (ref) => ref.watch(playerEngineProvider).snapshots,
);

final positionProvider = StreamProvider<Duration>(
  (ref) => ref.watch(playerEngineProvider).positionStream,
);

final currentSongProvider = Provider<Song?>(
  (ref) => ref.watch(playbackProvider.select((s) => s.value?.current)),
);

final playerControllerProvider = Provider<PlayerController>(
  (ref) => PlayerController(ref.watch(playerEngineProvider)),
);

/// Restores the last queue and position once the library is available.
/// Watched by the home shell; does nothing if something is already queued.
final resumePlaybackProvider = FutureProvider<void>((ref) async {
  final library = await ref.watch(libraryControllerProvider.future);
  final engine = ref.read(playerEngineProvider);
  if (!engine.snapshot.queue.isEmpty) return;
  final saved = ref.read(playbackMemoryProvider).read();
  if (saved == null) return;
  final restored = resolveSavedPlayback(saved, library);
  if (restored != null) await engine.restore(restored);
});

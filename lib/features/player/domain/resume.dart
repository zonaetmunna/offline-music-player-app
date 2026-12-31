import 'package:ondule/features/library/domain/library_snapshot.dart';
import 'package:ondule/features/player/domain/saved_playback.dart';

/// Maps a saved queue back onto the current library. Songs that were deleted
/// since are dropped. If the song that was playing is gone, playback resumes
/// at the start of the queue instead of a random position in another song.
RestoredPlayback? resolveSavedPlayback(
  SavedPlayback saved,
  LibrarySnapshot library,
) {
  final tracks = library.resolve(saved.trackIds);
  if (tracks.isEmpty) return null;
  final savedCurrentId = saved.index >= 0 && saved.index < saved.trackIds.length
      ? saved.trackIds[saved.index]
      : null;
  final index = tracks.indexWhere((s) => s.id == savedCurrentId);
  final original = saved.originalIds == null
      ? null
      : library.resolve(saved.originalIds!);
  return RestoredPlayback(
    tracks: tracks,
    original: original,
    index: index < 0 ? 0 : index,
    position: index < 0 ? Duration.zero : saved.position,
    repeat: saved.repeat,
  );
}

import 'package:ondule/core/storage/key_value_store.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';
import 'package:ondule/features/player/domain/saved_playback.dart';

class PrefsPlaybackMemory implements PlaybackMemory {
  new(this._store);

  final KeyValueStore _store;

  static const _tracks = 'resume.tracks';
  static const _original = 'resume.original';
  static const _index = 'resume.index';
  static const _position = 'resume.positionMs';
  static const _repeat = 'resume.repeat';

  @override
  SavedPlayback? read() {
    final tracks = _store.getStringList(_tracks);
    if (tracks == null || tracks.isEmpty) return null;
    final original = _store.getStringList(_original);
    return SavedPlayback(
      trackIds: _ids(tracks),
      originalIds: original == null ? null : _ids(original),
      index: _store.getInt(_index) ?? 0,
      position: Duration(milliseconds: _store.getInt(_position) ?? 0),
      repeat:
          QueueRepeat.values.asNameMap()[_store.getString(_repeat)] ??
          QueueRepeat.off,
    );
  }

  @override
  Future<void> write(SavedPlayback playback) async {
    await _store.setStringList(_tracks, _strings(playback.trackIds));
    final original = playback.originalIds;
    if (original == null) {
      await _store.remove(_original);
    } else {
      await _store.setStringList(_original, _strings(original));
    }
    await _store.setInt(_index, playback.index);
    await _store.setInt(_position, playback.position.inMilliseconds);
    await _store.setString(_repeat, playback.repeat.name);
  }

  @override
  Future<void> clear() async {
    for (final key in [_tracks, _original, _index, _position, _repeat]) {
      await _store.remove(key);
    }
  }

  static List<int> _ids(List<String> raw) =>
      raw.map(int.tryParse).nonNulls.toList();

  static List<String> _strings(List<int> ids) =>
      ids.map((id) => '$id').toList();
}

import 'package:ondule/features/library/domain/song.dart';

/// Clips shorter than this are almost always ringtones or voice notes.
const minimumSongLength = Duration(seconds: 20);

String _clean(Object? value, String fallback) {
  final v = (value as String?)?.trim();
  if (v == null || v.isEmpty || v == '<unknown>') return fallback;
  return v;
}

int? _int(Object? value) => (value as num?)?.toInt();

String _withoutExtension(String name) {
  final dot = name.lastIndexOf('.');
  return dot > 0 ? name.substring(0, dot) : name;
}

/// Converts one row sent by the native MediaStore channel into a [Song].
/// Returns null for rows that are not usable music.
Song? songFromRow(Map<Object?, Object?> row) {
  final id = _int(row['id']);
  final uri = row['uri'] as String?;
  final duration = Duration(milliseconds: _int(row['durationMs']) ?? 0);
  if (id == null || uri == null || uri.isEmpty) return null;
  if (duration < minimumSongLength) return null;
  final added = _int(row['dateAddedSec']);
  final path = row['path'] as String?;
  final track = _int(row['track']);
  return Song(
    id: id,
    title: _clean(
      row['title'],
      _withoutExtension(_clean(row['displayName'], 'Untitled')),
    ),
    artist: _clean(row['artist'], 'Unknown artist'),
    album: _clean(row['album'], 'Unknown album'),
    albumId: _int(row['albumId']),
    artistId: _int(row['artistId']),
    uri: uri,
    path: (path == null || path.isEmpty) ? null : path,
    duration: duration,
    // MediaStore stores disc * 1000 + track for multi-disc albums.
    trackNumber: track == null ? null : track % 1000,
    dateAdded: added == null
        ? null
        : DateTime.fromMillisecondsSinceEpoch(added * 1000),
  );
}

import 'dart:io';

import 'package:ondule/features/library/domain/library_repository.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:path/path.dart' as p;

/// The media notification needs artwork as a file URI, so embedded art is
/// written once to the app's cache directory.
class NotificationArtwork {
  new(this._source, this._cacheDir);

  final ArtworkSource _source;
  final Future<Directory> Function() _cacheDir;

  Future<Uri?> call(Song song) async {
    final dir = Directory(p.join((await _cacheDir()).path, 'artwork'));
    final file = File(p.join(dir.path, 'song_${song.id}.jpg'));
    if (file.existsSync()) return file.uri;
    final albumId = song.albumId;
    final bytes =
        await _source.load(ArtworkKind.song, song.id, size: 512) ??
        (albumId == null
            ? null
            : await _source.load(ArtworkKind.album, albumId, size: 512));
    if (bytes == null) return null;
    await dir.create(recursive: true);
    await file.writeAsBytes(bytes, flush: true);
    return file.uri;
  }
}

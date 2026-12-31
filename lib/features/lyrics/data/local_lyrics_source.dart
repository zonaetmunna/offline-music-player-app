import 'dart:io';

import 'package:audio_metadata_reader/audio_metadata_reader.dart';
import 'package:flutter/foundation.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:path/path.dart' as p;

/// Reads lyrics that already live on the phone.
abstract interface class LocalLyricsSource {
  /// Contents of `<song name>.lrc` next to the audio file, if readable.
  Future<String?> sidecar(Song song);

  /// Lyrics stored inside the file's tags (ID3 USLT, Vorbis LYRICS, MP4).
  Future<String?> embedded(Song song);
}

class FileLyricsSource implements LocalLyricsSource {
  const new();

  @override
  Future<String?> sidecar(Song song) async {
    final path = song.path;
    if (path == null) return null;
    final base = p.withoutExtension(path);
    for (final candidate in ['$base.lrc', '$base.LRC']) {
      try {
        final file = File(candidate);
        if (file.existsSync()) return await file.readAsString();
      } on FileSystemException {
        // Android 13+ may hide non-media files from other apps; that is
        // expected and simply means "no sidecar".
        return null;
      }
    }
    return null;
  }

  @override
  Future<String?> embedded(Song song) async {
    final path = song.path;
    if (path == null) return null;
    try {
      final metadata = await compute(_readLyrics, path);
      return (metadata == null || metadata.trim().isEmpty) ? null : metadata;
    } on Exception {
      return null;
    }
  }
}

String? _readLyrics(String path) {
  final file = File(path);
  if (!file.existsSync()) return null;
  return readMetadata(file).lyrics;
}

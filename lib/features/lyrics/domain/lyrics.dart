import 'package:flutter/foundation.dart';

@immutable
class LyricLine {
  const new(this.time, this.text);

  final Duration time;
  final String text;

  /// Lines without words mark an instrumental break.
  bool get isBreak => text.trim().isEmpty;

  @override
  bool operator ==(Object other) =>
      other is LyricLine && other.time == time && other.text == text;

  @override
  int get hashCode => Object.hash(time, text);

  @override
  String toString() => 'LyricLine($time, $text)';
}

enum LyricsOrigin {
  sidecarFile('From a .lrc file next to the song'),
  embedded('From the song file'),
  lrclib('From LRCLIB, saved on this phone');

  new(this.label);
  final String label;
}

sealed class Lyrics {
  const new();
}

final class SyncedLyrics extends Lyrics {
  const new(this.lines, {this.origin});
  final List<LyricLine> lines;
  final LyricsOrigin? origin;
}

final class PlainLyrics extends Lyrics {
  const new(this.text, {this.origin});
  final String text;
  final LyricsOrigin? origin;
}

final class InstrumentalTrack extends Lyrics {
  const new();
}

final class NoLyrics extends Lyrics {
  const new();
}

import 'package:ondule/features/lyrics/domain/lyrics.dart';

final _timeTag = RegExp(r'\[(\d{1,3}):(\d{1,2})(?:[.:](\d{1,3}))?\]');
final _metaTag = RegExp(r'^\[([a-zA-Z]+):(.*)\]$');
final _wordTag = RegExp(r'<\d{1,3}:\d{1,2}(?:[.:]\d{1,3})?>');

/// Parses LRC text into time-coded lines.
///
/// Supports several time tags on one line (`[00:12.00][01:30.50]Chorus`),
/// two- or three-digit fractions, the `[offset:±ms]` tag, and strips
/// enhanced word tags (`<00:12.34>`). Text without any time tags is
/// returned as [PlainLyrics]; blank input gives [NoLyrics].
Lyrics parseLyrics(String raw, {LyricsOrigin? origin}) {
  final text = raw.replaceFirst('\uFEFF', '').replaceAll('\r\n', '\n');
  if (text.trim().isEmpty) return const NoLyrics();

  var offset = Duration.zero;
  final lines = <LyricLine>[];
  final plain = <String>[];

  for (final rawLine in text.split('\n')) {
    final line = rawLine.trim();
    final stamps = _timeTag.allMatches(line).toList();
    if (stamps.isEmpty) {
      final meta = _metaTag.firstMatch(line);
      if (meta != null) {
        if (meta.group(1)!.toLowerCase() == 'offset') {
          final ms = int.tryParse(meta.group(2)!.trim().replaceAll('+', ''));
          if (ms != null) offset = Duration(milliseconds: ms);
        }
        continue;
      }
      plain.add(rawLine.trimRight());
      continue;
    }
    final words = line
        .substring(stamps.last.end)
        .replaceAll(_wordTag, '')
        .replaceAll(RegExp(r'\s{2,}'), ' ')
        .trim();
    for (final stamp in stamps) {
      lines.add(LyricLine(_toDuration(stamp), words));
    }
  }

  if (lines.isEmpty) {
    final body = plain.join('\n').trim();
    return body.isEmpty ? const NoLyrics() : PlainLyrics(body, origin: origin);
  }

  // A positive offset makes lyrics appear sooner.
  final shifted = [
    for (final l in lines) LyricLine(_clamp(l.time - offset), l.text),
  ]..sort((a, b) => a.time.compareTo(b.time));
  return SyncedLyrics(List.unmodifiable(shifted), origin: origin);
}

Duration _toDuration(RegExpMatch m) {
  final minutes = int.parse(m.group(1)!);
  final seconds = int.parse(m.group(2)!);
  final fraction = m.group(3);
  var millis = 0;
  if (fraction != null) {
    millis = switch (fraction.length) {
      1 => int.parse(fraction) * 100,
      2 => int.parse(fraction) * 10,
      _ => int.parse(fraction),
    };
  }
  return Duration(minutes: minutes, seconds: seconds, milliseconds: millis);
}

Duration _clamp(Duration d) => d.isNegative ? Duration.zero : d;

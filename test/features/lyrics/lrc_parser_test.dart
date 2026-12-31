import 'package:flutter_test/flutter_test.dart';
import 'package:ondule/features/lyrics/domain/lrc_parser.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';

void main() {
  group('parseLyrics', () {
    test('parses standard time tags into sorted lines', () {
      final result = parseLyrics('''
[ar:Mara Quill]
[ti:Paper Lanterns]
[00:12.50]We lit them one by one
[00:05.00]Down by the water
[01:02.345]and let the river run
''');
      expect(result, isA<SyncedLyrics>());
      final lines = (result as SyncedLyrics).lines;
      expect(lines.map((l) => l.text), [
        'Down by the water',
        'We lit them one by one',
        'and let the river run',
      ]);
      expect(lines[1].time, const Duration(seconds: 12, milliseconds: 500));
      expect(
        lines[2].time,
        const Duration(minutes: 1, seconds: 2, milliseconds: 345),
      );
    });

    test('expands several time tags on one line', () {
      final lines = (parseLyrics(
        '[00:10.00][00:40.00]Chorus line',
      ) as SyncedLyrics).lines;
      expect(lines, const [
        LyricLine(Duration(seconds: 10), 'Chorus line'),
        LyricLine(Duration(seconds: 40), 'Chorus line'),
      ]);
    });

    test('accepts tags without fraction and with one or colon fraction', () {
      final lines = (parseLyrics(
        '[00:03]A\n[00:04.5]B\n[00:05:20]C',
      ) as SyncedLyrics).lines;
      expect(lines.map((l) => l.time.inMilliseconds), [3000, 4500, 5200]);
    });

    test('applies a positive offset by showing lines sooner', () {
      final lines = (parseLyrics(
        '[offset:+500]\n[00:10.00]Line\n[00:00.20]Intro',
      ) as SyncedLyrics).lines;
      expect(lines.first.time, Duration.zero, reason: 'clamped at zero');
      expect(lines.last.time, const Duration(milliseconds: 9500));
    });

    test('strips enhanced word timestamps', () {
      final lines = (parseLyrics(
        '[00:01.00]<00:01.00>Hello <00:01.50>there',
      ) as SyncedLyrics).lines;
      expect(lines.single.text, 'Hello there');
    });

    test('keeps empty timed lines as instrumental breaks', () {
      final lines =
          (parseLyrics('[00:01.00]Words\n[00:09.00]') as SyncedLyrics).lines;
      expect(lines.last.isBreak, isTrue);
    });

    test('handles BOM and Windows line endings', () {
      final result = parseLyrics('\uFEFF[00:01.00]One\r\n[00:02.00]Two\r\n');
      expect((result as SyncedLyrics).lines.map((l) => l.text), ['One', 'Two']);
    });

    test('returns plain lyrics when there are no time tags', () {
      final result = parseLyrics('First verse\nSecond verse\n');
      expect(result, isA<PlainLyrics>());
      expect((result as PlainLyrics).text, 'First verse\nSecond verse');
    });

    test('returns NoLyrics for blank or metadata-only input', () {
      expect(parseLyrics('   \n'), isA<NoLyrics>());
      expect(parseLyrics('[ar:Someone]\n[ti:Song]'), isA<NoLyrics>());
    });

    test('carries the origin through', () {
      final result = parseLyrics(
        '[00:01.00]x',
        origin: LyricsOrigin.sidecarFile,
      );
      expect((result as SyncedLyrics).origin, LyricsOrigin.sidecarFile);
    });
  });
}

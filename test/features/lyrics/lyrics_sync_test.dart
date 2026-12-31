import 'package:flutter_test/flutter_test.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';
import 'package:ondule/features/lyrics/domain/lyrics_sync.dart';

void main() {
  const lines = [
    LyricLine(Duration(seconds: 5), 'one'),
    LyricLine(Duration(seconds: 10), 'two'),
    LyricLine(Duration(seconds: 15), 'three'),
  ];

  group('activeLineIndex', () {
    test('is -1 before the first line', () {
      expect(activeLineIndex(lines, const Duration(seconds: 4)), -1);
    });

    test('switches exactly on a line start', () {
      expect(activeLineIndex(lines, const Duration(seconds: 5)), 0);
      expect(
        activeLineIndex(lines, const Duration(seconds: 9, milliseconds: 999)),
        0,
      );
      expect(activeLineIndex(lines, const Duration(seconds: 10)), 1);
    });

    test('stays on the last line after it starts', () {
      expect(activeLineIndex(lines, const Duration(minutes: 9)), 2);
    });

    test('handles an empty list', () {
      expect(activeLineIndex(const [], Duration.zero), -1);
    });

    test('picks the last of several lines sharing a time', () {
      const dupes = [
        LyricLine(Duration(seconds: 1), 'a'),
        LyricLine(Duration(seconds: 1), 'b'),
      ];
      expect(activeLineIndex(dupes, const Duration(seconds: 1)), 1);
    });
  });

  group('lineProgress', () {
    test('is the fraction between this line and the next', () {
      expect(
        lineProgress(lines, 0, const Duration(milliseconds: 7500)),
        closeTo(0.5, 0.001),
      );
    });

    test('is 0 for an invalid index', () {
      expect(lineProgress(lines, -1, Duration.zero), 0);
    });
  });
}

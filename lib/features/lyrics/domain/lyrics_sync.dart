import 'package:ondule/features/lyrics/domain/lyrics.dart';

/// Index of the line being sung at [position], or -1 before the first line.
/// Lines must be sorted by time. Runs in O(log n), so it is cheap to call on
/// every position tick.
int activeLineIndex(List<LyricLine> lines, Duration position) {
  var low = 0;
  var high = lines.length - 1;
  var answer = -1;
  while (low <= high) {
    final mid = (low + high) >> 1;
    if (lines[mid].time <= position) {
      answer = mid;
      low = mid + 1;
    } else {
      high = mid - 1;
    }
  }
  return answer;
}

/// How far through the active line playback is, from 0 to 1. Useful for a
/// subtle progress fill on the highlighted line.
double lineProgress(List<LyricLine> lines, int index, Duration position) {
  if (index < 0 || index >= lines.length) return 0;
  final start = lines[index].time;
  final end = index + 1 < lines.length
      ? lines[index + 1].time
      : start + const Duration(seconds: 4);
  final span = (end - start).inMilliseconds;
  if (span <= 0) return 1;
  return ((position - start).inMilliseconds / span).clamp(0.0, 1.0);
}

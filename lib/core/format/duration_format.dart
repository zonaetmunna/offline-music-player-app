/// Formats a duration as `m:ss`, or `h:mm:ss` when it is an hour or longer.
String formatDuration(Duration duration) {
  final safe = duration.isNegative ? Duration.zero : duration;
  final hours = safe.inHours;
  final minutes = safe.inMinutes.remainder(60);
  final seconds = safe.inSeconds.remainder(60).toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:${minutes.toString().padLeft(2, '0')}:$seconds';
  }
  return '$minutes:$seconds';
}

/// Spoken form for screen readers, e.g. "3 minutes 5 seconds".
String describeDuration(Duration duration) {
  final minutes = duration.inMinutes;
  final seconds = duration.inSeconds.remainder(60);
  final parts = <String>[
    if (minutes > 0) '$minutes ${minutes == 1 ? 'minute' : 'minutes'}',
    '$seconds ${seconds == 1 ? 'second' : 'seconds'}',
  ];
  return parts.join(' ');
}

String pluralize(int count, String singular, [String? plural]) =>
    '$count ${count == 1 ? singular : (plural ?? '${singular}s')}';

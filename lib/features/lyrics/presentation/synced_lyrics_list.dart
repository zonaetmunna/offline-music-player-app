import 'package:flutter/rendering.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';
import 'package:ondule/features/lyrics/domain/lyrics_sync.dart';
import 'package:ondule/features/player/application/player_providers.dart';

/// Time-coded lyrics that follow playback. The current line is highlighted
/// and kept in view; tapping any line seeks there. Auto-follow pauses for a
/// few seconds while the listener scrolls by hand.
class SyncedLyricsList extends ConsumerStatefulWidget {
  const new({required this.lines, required this.onSeek, super.key});

  final List<LyricLine> lines;
  final ValueChanged<Duration> onSeek;

  @override
  ConsumerState<SyncedLyricsList> createState() => _SyncedLyricsListState();
}

class _SyncedLyricsListState extends ConsumerState<SyncedLyricsList> {
  late List<GlobalKey> _keys = _makeKeys();
  DateTime _userScrolledAt = DateTime.fromMillisecondsSinceEpoch(0);

  List<GlobalKey> _makeKeys() =>
      List.generate(widget.lines.length, (_) => GlobalKey());

  @override
  void didUpdateWidget(SyncedLyricsList oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.lines != widget.lines) _keys = _makeKeys();
  }

  void _follow(int index) {
    if (index < 0 || index >= _keys.length) return;
    if (DateTime.now().difference(_userScrolledAt).inSeconds < 4) return;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final target = _keys[index].currentContext;
      if (target == null || !mounted) return;
      final instant = MediaQuery.disableAnimationsOf(context);

      Scrollable.ensureVisible(
        target,
        alignment: 0.38,
        duration: instant ? Duration.zero : const Duration(milliseconds: 450),
        curve: Curves.easeOutCubic,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final lines = widget.lines;
    final active = ref.watch(
      positionProvider.select(
        (p) => activeLineIndex(lines, p.value ?? Duration.zero),
      ),
    );
    ref.listen(
      positionProvider.select(
        (p) => activeLineIndex(lines, p.value ?? Duration.zero),
      ),
      (_, next) => _follow(next),
    );
    final theme = Theme.of(context);
    final base = theme.textTheme.headlineSmall!.copyWith(
      fontWeight: FontWeight.w600,
      height: 1.3,
    );

    return NotificationListener<UserScrollNotification>(
      onNotification: (n) {
        if (n.direction != ScrollDirection.idle) {
          _userScrolledAt = DateTime.now();
        }
        return false;
      },
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 24, 24, 160),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final (i, line) in lines.indexed)
              _LyricRow(
                key: _keys[i],
                line: line,
                state: i == active
                    ? _LineState.active
                    : (i < active ? _LineState.past : _LineState.upcoming),
                style: base,
                onTap: () {
                  _userScrolledAt = DateTime.fromMillisecondsSinceEpoch(0);
                  widget.onSeek(line.time);
                },
              ),
          ],
        ),
      ),
    );
  }
}

enum _LineState { past, active, upcoming }

class _LyricRow extends StatelessWidget {
  const new({
    required this.line,
    required this.state,
    required this.style,
    required this.onTap,
    super.key,
  });

  final LyricLine line;
  final _LineState state;
  final TextStyle style;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final color = switch (state) {
      _LineState.active => scheme.primary,
      _LineState.past => scheme.onSurface.withValues(alpha: 0.38),
      _LineState.upcoming => scheme.onSurface.withValues(alpha: 0.62),
    };
    final text = line.isBreak ? '• • •' : line.text;
    return Semantics(
      button: true,
      selected: state == _LineState.active,
      label: line.isBreak ? 'Instrumental break' : line.text,
      hint: 'Seek to ${formatDuration(line.time)}',
      excludeSemantics: true,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
            child: AnimatedScale(
              scale: state == _LineState.active ? 1.0 : 0.94,
              alignment: Alignment.centerLeft,
              duration: const Duration(milliseconds: 220),
              child: AnimatedDefaultTextStyle(
                duration: const Duration(milliseconds: 220),
                style: style.copyWith(color: color),
                child: Text(text),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

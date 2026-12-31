import 'dart:async';
import 'dart:math' as math;

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/features/player/application/player_providers.dart';
import 'package:ondule/features/player/presentation/widgets/wave_track_shape.dart';

class SeekBar extends ConsumerStatefulWidget {
  const new({super.key});

  @override
  ConsumerState<SeekBar> createState() => _SeekBarState();
}

class _SeekBarState extends ConsumerState<SeekBar>
    with SingleTickerProviderStateMixin {
  late final AnimationController _wave = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1600),
  );
  double? _dragValue;

  @override
  void dispose() {
    _wave.dispose();
    super.dispose();
  }

  void _syncWave({required bool animate}) {
    if (animate && !_wave.isAnimating) {
      _wave.repeat();
    } else if (!animate && _wave.isAnimating) {
      _wave.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final snapshot = ref.watch(playbackProvider).value;
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final total = snapshot?.effectiveDuration ?? Duration.zero;
    final playing = snapshot?.isPlaying ?? false;
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    _syncWave(animate: playing && !reduceMotion);

    final maxMs = math.max(total.inMilliseconds, 1).toDouble();
    final value = (_dragValue ?? position.inMilliseconds.toDouble()).clamp(
      0.0,
      maxMs,
    );
    final shown = Duration(milliseconds: value.round());
    final labelStyle = theme.textTheme.labelMedium?.copyWith(
      color: theme.colorScheme.onSurfaceVariant,
      fontFeatures: const [FontFeature.tabularFigures()],
    );

    return Column(
      children: [
        TweenAnimationBuilder<double>(
          tween: Tween(end: playing && !reduceMotion ? 3.2 : 0),
          duration: const Duration(milliseconds: 400),
          builder: (context, amplitude, _) => AnimatedBuilder(
            animation: _wave,
            builder: (context, _) => SliderTheme(
              data: SliderTheme.of(context).copyWith(
                trackShape: WaveTrackShape(
                  amplitude: amplitude,
                  phase: _wave.value * 2 * math.pi,
                ),
              ),
              child: Slider(
                value: value,
                max: maxMs,
                onChanged: total == Duration.zero
                    ? null
                    : (v) => setState(() => _dragValue = v),
                onChangeEnd: (v) {
                  setState(() => _dragValue = null);
                  unawaited(
                    ref
                        .read(playerControllerProvider)
                        .seek(Duration(milliseconds: v.round())),
                  );
                },
                semanticFormatterCallback: (v) =>
                    '${describeDuration(Duration(milliseconds: v.round()))} '
                    'of ${describeDuration(total)}',
              ),
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 24),
          child: ExcludeSemantics(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(formatDuration(shown), style: labelStyle),
                Text('-${formatDuration(total - shown)}', style: labelStyle),
              ],
            ),
          ),
        ),
      ],
    );
  }
}

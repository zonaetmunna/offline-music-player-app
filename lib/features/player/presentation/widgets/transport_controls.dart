import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/features/player/application/player_providers.dart';
import 'package:ondule/features/player/domain/queue_repeat.dart';

class TransportControls extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final scheme = Theme.of(context).colorScheme;
    final snapshot = ref.watch(playbackProvider).value;
    final playing = snapshot?.isPlaying ?? false;
    final shuffled = snapshot?.queue.isShuffled ?? false;
    final repeat = snapshot?.queue.repeat ?? QueueRepeat.off;
    final player = ref.read(playerControllerProvider);
    final off = scheme.onSurfaceVariant;

    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceEvenly,
      children: [
        Semantics(
          toggled: shuffled,
          child: IconButton(
            iconSize: 26,
            tooltip: shuffled ? 'Shuffle on' : 'Shuffle off',
            color: shuffled ? scheme.primary : off,
            icon: const Icon(Icons.shuffle_rounded),
            onPressed: () => unawaited(player.toggleShuffle()),
          ),
        ),
        IconButton(
          iconSize: 40,
          tooltip: 'Previous',
          icon: const Icon(Icons.skip_previous_rounded),
          onPressed: () => unawaited(player.previous()),
        ),
        SizedBox.square(
          dimension: 80,
          child: FilledButton(
            style: FilledButton.styleFrom(
              shape: const CircleBorder(),
              padding: EdgeInsets.zero,
            ),
            onPressed: () => unawaited(player.togglePlay()),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 180),
              transitionBuilder: (child, animation) =>
                  ScaleTransition(scale: animation, child: child),
              child: Icon(
                playing ? Icons.pause_rounded : Icons.play_arrow_rounded,
                key: ValueKey(playing),
                size: 42,
                semanticLabel: playing ? 'Pause' : 'Play',
              ),
            ),
          ),
        ),
        IconButton(
          iconSize: 40,
          tooltip: 'Next',
          icon: const Icon(Icons.skip_next_rounded),
          onPressed: () => unawaited(player.next()),
        ),
        IconButton(
          iconSize: 26,
          tooltip: repeat.label,
          color: repeat == QueueRepeat.off ? off : scheme.primary,
          icon: Icon(
            repeat == QueueRepeat.one
                ? Icons.repeat_one_rounded
                : Icons.repeat_rounded,
          ),
          onPressed: () => unawaited(player.cycleRepeat()),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/navigation/transitions.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/player/application/player_providers.dart';
import 'package:ondule/features/player/presentation/now_playing_screen.dart';

/// Compact player above the navigation bar. Tap or swipe up to expand.
class MiniPlayer extends ConsumerWidget {
  const new({super.key});

  static const heroTag = 'now-playing-artwork';

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final song = ref.watch(currentSongProvider);
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return AnimatedSize(
      duration: const Duration(milliseconds: 220),
      curve: Curves.easeOutCubic,
      child: song == null
          ? const SizedBox(width: double.infinity)
          : Padding(
              padding: const EdgeInsets.fromLTRB(10, 6, 10, 6),
              child: Material(
                color: scheme.surfaceContainerHigh,
                borderRadius: BorderRadius.circular(20),
                clipBehavior: Clip.antiAlias,
                child: Semantics(
                  container: true,
                  label: 'Now playing ${song.title} by ${song.artist}',
                  hint: 'Opens the player',
                  child: InkWell(
                    onTap: () => _open(context),
                    child: GestureDetector(
                      onVerticalDragEnd: (details) {
                        if ((details.primaryVelocity ?? 0) < -200) {
                          _open(context);
                        }
                      },
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Padding(
                            padding: const EdgeInsets.fromLTRB(8, 8, 4, 6),
                            child: Row(
                              children: [
                                Hero(
                                  tag: heroTag,
                                  child: ArtworkImage.song(song, size: 46),
                                ),
                                const SizedBox(width: 12),
                                Expanded(
                                  child: ExcludeSemantics(
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          song.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: text.titleSmall?.copyWith(
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                        Text(
                                          song.artist,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: text.bodySmall?.copyWith(
                                            color: scheme.onSurfaceVariant,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ),
                                const _PlayPauseButton(),
                                IconButton(
                                  tooltip: 'Next',
                                  icon: const Icon(Icons.skip_next_rounded),
                                  onPressed: () => unawaited(
                                    ref.read(playerControllerProvider).next(),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const _ProgressLine(),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
            ),
    );
  }

  void _open(BuildContext context) =>
      Navigator.of(context).push(sheetRoute<void>(const NowPlayingScreen()));
}

class _PlayPauseButton extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playing = ref.watch(
      playbackProvider.select((s) => s.value?.isPlaying ?? false),
    );
    return IconButton(
      tooltip: playing ? 'Pause' : 'Play',
      icon: Icon(playing ? Icons.pause_rounded : Icons.play_arrow_rounded),
      iconSize: 30,
      onPressed: () =>
          unawaited(ref.read(playerControllerProvider).togglePlay()),
    );
  }
}

class _ProgressLine extends ConsumerWidget {
  const new();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final total = ref.watch(
      playbackProvider.select((s) => s.value?.effectiveDuration),
    );
    final position = ref.watch(positionProvider).value ?? Duration.zero;
    final ms = total?.inMilliseconds ?? 0;
    final progress = ms == 0 ? 0.0 : position.inMilliseconds / ms;
    return ExcludeSemantics(
      child: LinearProgressIndicator(
        value: progress.clamp(0.0, 1.0),
        minHeight: 3,
        backgroundColor: Colors.transparent,
      ),
    );
  }
}

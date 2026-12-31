import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/core/widgets/wave_bars.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/player/application/player_providers.dart';

Future<void> showQueueSheet(BuildContext context) => showModalBottomSheet<void>(
  context: context,
  isScrollControlled: true,
  useSafeArea: true,
  builder: (_) => DraggableScrollableSheet(
    expand: false,
    initialChildSize: 0.72,
    minChildSize: 0.4,
    maxChildSize: 0.95,
    builder: (context, controller) => QueueList(scrollController: controller),
  ),
);

class QueueList extends ConsumerWidget {
  const new({this.scrollController, super.key});

  final ScrollController? scrollController;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final snapshot = ref.watch(playbackProvider).value;
    final queue = snapshot?.queue;
    final player = ref.read(playerControllerProvider);
    if (queue == null || queue.isEmpty) {
      return const Center(child: Text('The queue is empty'));
    }
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
          child: Row(
            children: [
              Expanded(
                child: Semantics(
                  header: true,
                  child: Text('Queue', style: theme.textTheme.headlineSmall),
                ),
              ),
              Text(
                [
                  pluralize(queue.length, 'song'),
                  if (queue.isShuffled) 'shuffled',
                ].join(' · '),
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: ReorderableListView.builder(
            scrollController: scrollController,
            buildDefaultDragHandles: false,
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: queue.length,
            onReorderItem: (from, to) => unawaited(player.move(from, to)),
            itemBuilder: (context, index) {
              final song = queue.tracks[index];
              final isCurrent = index == queue.index;
              return Material(
                key: ValueKey('queue-$index-${song.id}'),
                color: isCurrent
                    ? theme.colorScheme.primary.withValues(alpha: 0.1)
                    : Colors.transparent,
                child: ListTile(
                  contentPadding: const EdgeInsets.only(left: 4, right: 8),
                  onTap: () => unawaited(player.jumpTo(index)),
                  leading: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      ReorderableDragStartListener(
                        index: index,
                        child: const Padding(
                          padding: EdgeInsets.all(12),
                          child: Icon(
                            Icons.drag_indicator_rounded,
                            semanticLabel: 'Drag to reorder',
                          ),
                        ),
                      ),
                      if (isCurrent)
                        SizedBox.square(
                          dimension: 44,
                          child: Center(
                            child: WaveBars(
                              playing: snapshot?.isPlaying ?? false,
                            ),
                          ),
                        )
                      else
                        ArtworkImage.song(song, size: 44, radius: 10),
                    ],
                  ),
                  title: Text(
                    song.title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: isCurrent
                        ? TextStyle(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w700,
                          )
                        : null,
                  ),
                  subtitle: Text(
                    song.artist,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  trailing: IconButton(
                    tooltip: 'Remove ${song.title} from queue',
                    icon: const Icon(Icons.remove_circle_outline_rounded),
                    onPressed: () => unawaited(player.remove(index)),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/features/library/application/library_view_providers.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/domain/song_sort.dart';
import 'package:ondule/features/library/presentation/widgets/no_matches.dart';
import 'package:ondule/features/library/presentation/widgets/song_tile.dart';
import 'package:ondule/features/player/application/player_providers.dart';

class SongsTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(visibleSongsProvider).value ?? const <Song>[];
    final query = ref.watch(searchQueryProvider);
    if (songs.isEmpty && query.isNotEmpty) return NoMatches(query: query);
    final player = ref.read(playerControllerProvider);
    return ListView.builder(
      key: const PageStorageKey('songs'),
      padding: const EdgeInsets.only(bottom: 24),
      itemCount: songs.length + 1,
      itemBuilder: (context, index) {
        if (index == 0) return _SongsToolbar(songs: songs);
        return SongTile(
          song: songs[index - 1],
          onTap: () =>
              unawaited(player.playSongs(songs, startIndex: index - 1)),
        );
      },
    );
  }
}

class _SongsToolbar extends ConsumerWidget {
  const new({required this.songs});

  final List<Song> songs;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final choice = ref.watch(songSortProvider);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 8, 4),
      child: Row(
        children: [
          FilledButton.tonalIcon(
            onPressed: songs.isEmpty
                ? null
                : () => unawaited(
                    ref.read(playerControllerProvider).shuffleAll(songs),
                  ),
            icon: const Icon(Icons.shuffle_rounded),
            label: const Text('Shuffle'),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              pluralize(songs.length, 'song'),
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
          PopupMenuButton<SongSort>(
            tooltip: 'Sort songs',
            onSelected: ref.read(songSortProvider.notifier).choose,
            itemBuilder: (context) => [
              for (final sort in SongSort.values)
                CheckedPopupMenuItem(
                  value: sort,
                  checked: sort == choice.sort,
                  child: Text(sort.label),
                ),
            ],
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(choice.sort.label, style: theme.textTheme.labelLarge),
                  const SizedBox(width: 4),
                  Icon(
                    choice.descending
                        ? Icons.arrow_upward_rounded
                        : Icons.arrow_downward_rounded,
                    size: 18,
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }
}

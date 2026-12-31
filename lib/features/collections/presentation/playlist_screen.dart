import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/core/widgets/empty_state.dart';
import 'package:ondule/features/collections/application/collections_providers.dart';
import 'package:ondule/features/collections/presentation/playlist_name_dialog.dart';
import 'package:ondule/features/collections/presentation/playlist_tile_art.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/library/presentation/widgets/collection_header.dart';
import 'package:ondule/features/player/application/player_providers.dart';

class PlaylistScreen extends ConsumerWidget {
  const new({required this.playlistId, super.key});

  final int playlistId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlist = ref
        .watch(playlistsProvider)
        .value
        ?.where((p) => p.id == playlistId)
        .firstOrNull;
    final entries = ref.watch(playlistSongsProvider(playlistId));
    final player = ref.read(playerControllerProvider);

    if (playlist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          title: 'Playlist not found',
          message: 'It may have been deleted.',
        ),
      );
    }

    Future<void> rename() async {
      final name = await showPlaylistNameDialog(
        context,
        title: 'Rename playlist',
        confirmLabel: 'Save',
        initial: playlist.name,
      );
      if (name != null) {
        await ref.read(playlistsProvider.notifier).rename(playlistId, name);
      }
    }

    Future<void> delete() async {
      final navigator = Navigator.of(context);
      if (await confirmDelete(context, playlist.name)) {
        await ref.read(playlistsProvider.notifier).delete(playlistId);
        navigator.pop();
      }
    }

    return Scaffold(
      appBar: AppBar(
        actions: [
          IconButton(
            tooltip: 'Rename playlist',
            icon: const Icon(Icons.edit_rounded),
            onPressed: () => unawaited(rename()),
          ),
          IconButton(
            tooltip: 'Delete playlist',
            icon: const Icon(Icons.delete_outline_rounded),
            onPressed: () => unawaited(delete()),
          ),
        ],
      ),
      body: entries.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (error, _) =>
            EmptyState(title: 'Couldn’t open playlist', message: '$error'),
        data: (list) {
          final songs = [for (final e in list) e.song];
          final header = CollectionHeader(
            artwork: PlaylistTileArt(seed: playlistId, size: 160),
            eyebrow: 'Playlist',
            title: playlist.name,
            details: pluralize(songs.length, 'song'),
            onPlay: songs.isEmpty
                ? null
                : () => unawaited(player.playSongs(songs)),
            onShuffle: songs.isEmpty
                ? null
                : () => unawaited(player.shuffleAll(songs)),
          );
          if (songs.isEmpty) {
            return ListView(
              children: [
                header,
                const Padding(
                  padding: EdgeInsets.all(20),
                  child: Text(
                    'This playlist is empty. In the library, open ⋮ on a song '
                    'and choose Add to playlist.',
                  ),
                ),
              ],
            );
          }
          final controller = ref.read(
            playlistSongsProvider(playlistId).notifier,
          );
          return ReorderableListView.builder(
            header: header,
            buildDefaultDragHandles: false,
            padding: const EdgeInsets.only(bottom: 24),
            itemCount: list.length,
            onReorderItem: (from, to) => unawaited(controller.move(from, to)),
            itemBuilder: (context, index) {
              final song = list[index].song;
              return ListTile(
                key: ValueKey('pl-${list[index].position}-${song.id}'),
                contentPadding: const EdgeInsets.only(left: 4, right: 8),
                onTap: () =>
                    unawaited(player.playSongs(songs, startIndex: index)),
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
                    ArtworkImage.song(song, size: 48),
                  ],
                ),
                title: Text(
                  song.title,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                subtitle: Text(
                  '${song.artist} · ${formatDuration(song.duration)}',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                trailing: IconButton(
                  tooltip: 'Remove ${song.title} from playlist',
                  icon: const Icon(Icons.remove_circle_outline_rounded),
                  onPressed: () => unawaited(controller.removeAt(index)),
                ),
              );
            },
          );
        },
      ),
    );
  }
}

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/features/collections/application/collections_providers.dart';
import 'package:ondule/features/collections/domain/playlist.dart';
import 'package:ondule/features/collections/presentation/playlist_name_dialog.dart';
import 'package:ondule/features/collections/presentation/playlist_tile_art.dart';

Future<void> showAddToPlaylist(BuildContext context, List<int> songIds) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => AddToPlaylistSheet(songIds: songIds),
    );

class AddToPlaylistSheet extends ConsumerWidget {
  const new({required this.songIds, super.key});

  final List<int> songIds;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final playlists = ref.watch(playlistsProvider).value ?? const <Playlist>[];
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);
    final controller = ref.read(playlistsProvider.notifier);

    void report(String message) {
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    return ConstrainedBox(
      constraints: BoxConstraints(
        maxHeight: MediaQuery.sizeOf(context).height * 0.7,
      ),
      child: ListView(
        shrinkWrap: true,
        padding: const EdgeInsets.only(bottom: 16),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 0, 20, 8),
            child: Semantics(
              header: true,
              child: Text(
                'Add to playlist',
                style: Theme.of(context).textTheme.headlineSmall,
              ),
            ),
          ),
          ListTile(
            leading: const CircleAvatar(child: Icon(Icons.add_rounded)),
            title: const Text('New playlist'),
            onTap: () async {
              final name = await showPlaylistNameDialog(context);
              if (name == null) return;
              await controller.create(name, songIds: songIds);
              report('Created “$name”');
            },
          ),
          for (final playlist in playlists)
            ListTile(
              leading: PlaylistTileArt(seed: playlist.id, size: 40),
              title: Text(playlist.name),
              subtitle: Text(pluralize(playlist.songCount, 'song')),
              onTap: () async {
                final added = await controller.addSongs(playlist.id, songIds);
                report(
                  added == 0
                      ? 'Already in “${playlist.name}”'
                      : 'Added to “${playlist.name}”',
                );
              },
            ),
        ],
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/navigation/transitions.dart';
import 'package:ondule/features/collections/application/collections_providers.dart';
import 'package:ondule/features/collections/presentation/add_to_playlist_sheet.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/presentation/album_screen.dart';
import 'package:ondule/features/library/presentation/artist_screen.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/player/application/player_providers.dart';

Future<void> showSongActions(BuildContext context, Song song) =>
    showModalBottomSheet<void>(
      context: context,
      useSafeArea: true,
      isScrollControlled: true,
      builder: (_) => SongActionsSheet(song: song),
    );

class SongActionsSheet extends ConsumerWidget {
  const new({required this.song, super.key});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final favorite = ref.watch(isFavoriteProvider(song.id));
    final player = ref.read(playerControllerProvider);
    final messenger = ScaffoldMessenger.of(context);
    final navigator = Navigator.of(context);

    void done(String message) {
      navigator.pop();
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
    }

    return SingleChildScrollView(
      padding: const EdgeInsets.only(bottom: 16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          ListTile(
            leading: ArtworkImage.song(song, size: 56, radius: 14),
            title: Text(
              song.title,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: theme.textTheme.titleMedium,
            ),
            subtitle: Text('${song.artist} · ${song.album}', maxLines: 1),
          ),
          const Divider(indent: 20, endIndent: 20),
          ListTile(
            leading: const Icon(Icons.playlist_play_rounded),
            title: const Text('Play next'),
            onTap: () {
              unawaited(player.playNext(song));
              done('“${song.title}” plays next');
            },
          ),
          ListTile(
            leading: const Icon(Icons.queue_music_rounded),
            title: const Text('Add to queue'),
            onTap: () {
              unawaited(player.addToQueue(song));
              done('Added to the queue');
            },
          ),
          ListTile(
            leading: const Icon(Icons.playlist_add_rounded),
            title: const Text('Add to playlist…'),
            onTap: () {
              final host = navigator.context;
              navigator.pop();
              unawaited(showAddToPlaylist(host, [song.id]));
            },
          ),
          ListTile(
            leading: Icon(
              favorite ? Icons.favorite_rounded : Icons.favorite_border_rounded,
              color: favorite ? theme.colorScheme.primary : null,
            ),
            title: Text(
              favorite ? 'Remove from favourites' : 'Add to favourites',
            ),
            onTap: () {
              unawaited(ref.read(favoritesProvider.notifier).toggle(song.id));
              done(
                favorite ? 'Removed from favourites' : 'Added to favourites',
              );
            },
          ),
          if (song.albumId case final albumId?)
            ListTile(
              leading: const Icon(Icons.album_rounded),
              title: const Text('Go to album'),
              onTap: () {
                navigator
                  ..pop()
                  ..push(fadeThroughRoute<void>(AlbumScreen(albumId: albumId)));
              },
            ),
          ListTile(
            leading: const Icon(Icons.person_rounded),
            title: const Text('Go to artist'),
            onTap: () {
              navigator
                ..pop()
                ..push(fadeThroughRoute<void>(ArtistScreen(name: song.artist)));
            },
          ),
        ],
      ),
    );
  }
}

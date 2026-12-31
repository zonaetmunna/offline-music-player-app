import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/core/widgets/empty_state.dart';
import 'package:ondule/features/collections/application/collections_providers.dart';
import 'package:ondule/features/collections/presentation/playlist_tile_art.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/presentation/widgets/collection_header.dart';
import 'package:ondule/features/library/presentation/widgets/song_tile.dart';
import 'package:ondule/features/player/application/player_providers.dart';

class FavoritesScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final songs = ref.watch(favoriteSongsProvider).value ?? const <Song>[];
    final player = ref.read(playerControllerProvider);
    return Scaffold(
      appBar: AppBar(),
      body: songs.isEmpty
          ? const EmptyState(
              icon: Icons.favorite_border_rounded,
              title: 'No favourites yet',
              message: 'Tap the heart on the player, or use ⋮ on any song.',
            )
          : ListView.builder(
              padding: const EdgeInsets.only(bottom: 24),
              itemCount: songs.length + 1,
              itemBuilder: (context, index) {
                if (index == 0) {
                  return CollectionHeader(
                    artwork: const PlaylistTileArt(
                      seed: 0,
                      size: 160,
                      icon: Icons.favorite_rounded,
                    ),
                    eyebrow: 'Collection',
                    title: 'Favourites',
                    details: pluralize(songs.length, 'song'),
                    onPlay: () => unawaited(player.playSongs(songs)),
                    onShuffle: () => unawaited(player.shuffleAll(songs)),
                  );
                }
                return SongTile(
                  song: songs[index - 1],
                  onTap: () =>
                      unawaited(player.playSongs(songs, startIndex: index - 1)),
                );
              },
            ),
    );
  }
}

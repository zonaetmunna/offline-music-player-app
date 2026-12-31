import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/core/widgets/empty_state.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/domain/library_repository.dart';
import 'package:ondule/features/library/domain/song_sort.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/library/presentation/widgets/collection_header.dart';
import 'package:ondule/features/library/presentation/widgets/song_tile.dart';
import 'package:ondule/features/player/application/player_providers.dart';

class ArtistScreen extends ConsumerWidget {
  const new({required this.name, super.key});

  final String name;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryControllerProvider).value;
    final artist = library?.artists.where((a) => a.name == name).firstOrNull;
    if (library == null || artist == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          title: 'Artist not found',
          message: 'Their songs may have been removed from this phone.',
        ),
      );
    }
    final songs = sortSongs(library.songsForArtist(name), SongSort.album);
    final player = ref.read(playerControllerProvider);
    return Scaffold(
      appBar: AppBar(),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: songs.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return CollectionHeader(
              artwork: ArtworkImage(
                kind: ArtworkKind.album,
                id: artist.coverAlbumId,
                size: 180,
                circular: true,
              ),
              eyebrow: 'Artist',
              title: artist.name,
              details:
                  '${pluralize(artist.songCount, 'song')} · '
                  '${pluralize(artist.albumCount, 'album')}',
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

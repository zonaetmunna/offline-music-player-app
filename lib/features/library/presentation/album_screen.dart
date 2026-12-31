import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/core/widgets/empty_state.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/domain/library_repository.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/library/presentation/widgets/collection_header.dart';
import 'package:ondule/features/library/presentation/widgets/song_tile.dart';
import 'package:ondule/features/player/application/player_providers.dart';

class AlbumScreen extends ConsumerWidget {
  const new({required this.albumId, super.key});

  final int albumId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryControllerProvider).value;
    final album = library?.albums.where((a) => a.id == albumId).firstOrNull;
    if (library == null || album == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const EmptyState(
          title: 'Album not found',
          message: 'It may have been removed from this phone.',
        ),
      );
    }
    final songs = library.songsForAlbum(albumId);
    final player = ref.read(playerControllerProvider);
    final minutes = album.totalDuration.inMinutes;
    return Scaffold(
      appBar: AppBar(),
      body: ListView.builder(
        padding: const EdgeInsets.only(bottom: 24),
        itemCount: songs.length + 1,
        itemBuilder: (context, index) {
          if (index == 0) {
            return CollectionHeader(
              artwork: Hero(
                tag: 'album-$albumId',
                child: ArtworkImage(
                  kind: ArtworkKind.album,
                  id: albumId,
                  size: 220,
                  radius: 24,
                ),
              ),
              eyebrow: 'Album',
              title: album.title,
              details:
                  '${album.artist} · ${pluralize(songs.length, 'song')} · '
                  '$minutes min',
              onPlay: () => unawaited(player.playSongs(songs)),
              onShuffle: () => unawaited(player.shuffleAll(songs)),
            );
          }
          final song = songs[index - 1];
          return SongTile(
            song: song,
            leadingNumber: song.trackNumber == null || song.trackNumber == 0
                ? index
                : song.trackNumber! % 1000,
            onTap: () =>
                unawaited(player.playSongs(songs, startIndex: index - 1)),
          );
        },
      ),
    );
  }
}

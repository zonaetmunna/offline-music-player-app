import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/core/navigation/transitions.dart';
import 'package:ondule/features/library/application/library_view_providers.dart';
import 'package:ondule/features/library/domain/artist.dart';
import 'package:ondule/features/library/domain/library_repository.dart';
import 'package:ondule/features/library/presentation/artist_screen.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/library/presentation/widgets/no_matches.dart';

class ArtistsTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final artists = ref.watch(visibleArtistsProvider).value ?? const <Artist>[];
    final query = ref.watch(searchQueryProvider);
    if (artists.isEmpty && query.isNotEmpty) return NoMatches(query: query);
    return ListView.builder(
      key: const PageStorageKey('artists'),
      padding: const EdgeInsets.only(top: 8, bottom: 24),
      itemCount: artists.length,
      itemBuilder: (context, index) {
        final artist = artists[index];
        return ListTile(
          leading: ArtworkImage(
            kind: ArtworkKind.album,
            id: artist.coverAlbumId,
            size: 52,
            circular: true,
          ),
          title: Text(
            artist.name,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          subtitle: Text(
            '${pluralize(artist.songCount, 'song')} · '
            '${pluralize(artist.albumCount, 'album')}',
          ),
          trailing: const Icon(Icons.chevron_right_rounded),
          onTap: () => Navigator.of(context)
              .push(fadeThroughRoute<void>(ArtistScreen(name: artist.name))),
        );
      },
    );
  }
}

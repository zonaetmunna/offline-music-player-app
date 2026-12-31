import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/navigation/transitions.dart';
import 'package:ondule/features/library/application/library_view_providers.dart';
import 'package:ondule/features/library/domain/album.dart';
import 'package:ondule/features/library/domain/library_repository.dart';
import 'package:ondule/features/library/presentation/album_screen.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/library/presentation/widgets/no_matches.dart';

class AlbumsTab extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final albums = ref.watch(visibleAlbumsProvider).value ?? const <Album>[];
    final query = ref.watch(searchQueryProvider);
    if (albums.isEmpty && query.isNotEmpty) return NoMatches(query: query);
    return GridView.builder(
      key: const PageStorageKey('albums'),
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 24),
      gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
        maxCrossAxisExtent: 200,
        mainAxisSpacing: 16,
        crossAxisSpacing: 16,
        childAspectRatio: 0.74,
      ),
      itemCount: albums.length,
      itemBuilder: (context, index) => _AlbumCard(album: albums[index]),
    );
  }
}

class _AlbumCard extends StatelessWidget {
  const new({required this.album});

  final Album album;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Semantics(
      button: true,
      label: 'Album ${album.title} by ${album.artist}',
      excludeSemantics: true,
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: () =>
            Navigator.of(context)
                .push(fadeThroughRoute<void>(AlbumScreen(albumId: album.id))),
        child: LayoutBuilder(
          builder: (context, constraints) => Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Hero(
                tag: 'album-${album.id}',
                child: ArtworkImage(
                  kind: ArtworkKind.album,
                  id: album.id,
                  size: constraints.maxWidth,
                  radius: 20,
                ),
              ),
              const SizedBox(height: 8),
              Text(
                album.title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w700,
                ),
              ),
              Text(
                album.artist,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/core/navigation/transitions.dart';
import 'package:ondule/features/collections/application/collections_providers.dart';
import 'package:ondule/features/collections/domain/playlist.dart';
import 'package:ondule/features/collections/presentation/favorites_screen.dart';
import 'package:ondule/features/collections/presentation/playlist_name_dialog.dart';
import 'package:ondule/features/collections/presentation/playlist_screen.dart';
import 'package:ondule/features/collections/presentation/playlist_tile_art.dart';

class CollectionsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final playlists = ref.watch(playlistsProvider);
    final favoriteCount = ref.watch(favoritesProvider).value?.length ?? 0;

    Future<void> create() async {
      final name = await showPlaylistNameDialog(context);
      if (name != null) {
        await ref.read(playlistsProvider.notifier).create(name);
      }
    }

    return Scaffold(
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => unawaited(create()),
        icon: const Icon(Icons.add_rounded),
        label: const Text('New playlist'),
      ),
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 96),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 16),
              child: Semantics(
                header: true,
                child: Text(
                  'Collections',
                  style: theme.textTheme.headlineMedium,
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: _FavoritesCard(count: favoriteCount),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 28, 20, 4),
              child: Semantics(
                header: true,
                child: Text('Playlists', style: theme.textTheme.titleLarge),
              ),
            ),
            ...playlists.when(
              loading: () => const [
                Padding(
                  padding: EdgeInsets.all(24),
                  child: Center(child: CircularProgressIndicator()),
                ),
              ],
              error: (error, _) => [
                ListTile(title: Text('Couldn’t load playlists: $error')),
              ],
              data: (list) => list.isEmpty
                  ? [const _NoPlaylists()]
                  : [for (final p in list) _PlaylistTile(playlist: p)],
            ),
          ],
        ),
      ),
    );
  }
}

class _FavoritesCard extends StatelessWidget {
  const new({required this.count});

  final int count;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    return Material(
      borderRadius: BorderRadius.circular(24),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [scheme.primary, scheme.secondary],
          ),
        ),
        child: InkWell(
          onTap: () =>
              Navigator.of(context)
                  .push(fadeThroughRoute<void>(const FavoritesScreen())),
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Row(
              children: [
                Icon(Icons.favorite_rounded, size: 36, color: scheme.onPrimary),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Favourites',
                        style: theme.textTheme.titleLarge?.copyWith(
                          color: scheme.onPrimary,
                        ),
                      ),
                      Text(
                        pluralize(count, 'song'),
                        style: theme.textTheme.bodyMedium?.copyWith(
                          color: scheme.onPrimary.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right_rounded, color: scheme.onPrimary),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _NoPlaylists extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
      child: Text(
        'No playlists yet. Create one here, or use ⋮ → Add to playlist on '
        'any song.',
        style: theme.textTheme.bodyLarge?.copyWith(
          color: theme.colorScheme.onSurfaceVariant,
        ),
      ),
    );
  }
}

enum _PlaylistAction { rename, delete }

class _PlaylistTile extends ConsumerWidget {
  const new({required this.playlist});

  final Playlist playlist;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final controller = ref.read(playlistsProvider.notifier);
    return ListTile(
      leading: PlaylistTileArt(seed: playlist.id, size: 52),
      title: Text(playlist.name, maxLines: 1, overflow: TextOverflow.ellipsis),
      subtitle: Text(pluralize(playlist.songCount, 'song')),
      onTap: () => Navigator.of(
        context,
      ).push(fadeThroughRoute<void>(PlaylistScreen(playlistId: playlist.id))),
      trailing: PopupMenuButton<_PlaylistAction>(
        tooltip: 'Options for ${playlist.name}',
        onSelected: (action) async {
          switch (action) {
            case _PlaylistAction.rename:
              final name = await showPlaylistNameDialog(
                context,
                title: 'Rename playlist',
                confirmLabel: 'Save',
                initial: playlist.name,
              );
              if (name != null) await controller.rename(playlist.id, name);
            case _PlaylistAction.delete:
              if (await confirmDelete(context, playlist.name)) {
                await controller.delete(playlist.id);
              }
          }
        },
        itemBuilder: (_) => const [
          PopupMenuItem(value: _PlaylistAction.rename, child: Text('Rename')),
          PopupMenuItem(value: _PlaylistAction.delete, child: Text('Delete')),
        ],
      ),
    );
  }
}

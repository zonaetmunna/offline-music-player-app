import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/app/theme/app_theme.dart';
import 'package:ondule/features/collections/application/collections_providers.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/library/presentation/widgets/artwork_image.dart';
import 'package:ondule/features/library/presentation/widgets/song_actions_sheet.dart';
import 'package:ondule/features/lyrics/presentation/lyrics_view.dart';
import 'package:ondule/features/player/application/artwork_scheme_provider.dart';
import 'package:ondule/features/player/application/player_providers.dart';
import 'package:ondule/features/player/presentation/mini_player.dart';
import 'package:ondule/features/player/presentation/queue_sheet.dart';
import 'package:ondule/features/player/presentation/widgets/seek_bar.dart';
import 'package:ondule/features/player/presentation/widgets/transport_controls.dart';

class NowPlayingScreen extends ConsumerStatefulWidget {
  const new({this.startWithLyrics = false, super.key});

  final bool startWithLyrics;

  @override
  ConsumerState<NowPlayingScreen> createState() => _NowPlayingScreenState();
}

class _NowPlayingScreenState extends ConsumerState<NowPlayingScreen> {
  late bool _showLyrics = widget.startWithLyrics;

  @override
  Widget build(BuildContext context) {
    final song = ref.watch(currentSongProvider);
    final base = Theme.of(context);
    if (song == null) {
      return Scaffold(
        appBar: AppBar(),
        body: const Center(child: Text('Nothing is playing')),
      );
    }
    final scheme = ref
        .watch(
          artworkSchemeProvider((songId: song.id, brightness: base.brightness)),
        )
        .value;
    final theme = scheme == null ? base : AppTheme.fromScheme(scheme);

    return AnimatedTheme(
      data: theme,
      duration: const Duration(milliseconds: 600),
      child: Builder(
        builder: (context) {
          final colors = Theme.of(context).colorScheme;
          return Scaffold(
            body: DecoratedBox(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    colors.primaryContainer.withValues(alpha: 0.75),
                    colors.surface,
                  ],
                  stops: const [0, 0.7],
                ),
              ),
              child: SafeArea(
                child: Column(
                  children: [
                    _TopBar(song: song),
                    Expanded(
                      child: AnimatedSwitcher(
                        duration: const Duration(milliseconds: 260),
                        child: _showLyrics
                            ? LyricsView(key: ValueKey(song.id), song: song)
                            : _ArtworkPanel(song: song),
                      ),
                    ),
                    _TitleRow(song: song),
                    const SizedBox(height: 8),
                    const SeekBar(),
                    const SizedBox(height: 4),
                    const TransportControls(),
                    _BottomBar(
                      showLyrics: _showLyrics,
                      onToggleLyrics: () =>
                          setState(() => _showLyrics = !_showLyrics),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _TopBar extends StatelessWidget {
  const new({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Close player',
            iconSize: 32,
            icon: const Icon(Icons.keyboard_arrow_down_rounded),
            onPressed: () => Navigator.of(context).maybePop(),
          ),
          Expanded(
            child: Column(
              children: [
                Text(
                  'NOW PLAYING',
                  style: theme.textTheme.labelSmall?.copyWith(
                    letterSpacing: 1.8,
                    fontWeight: FontWeight.w700,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
                Text(
                  song.album,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.bodySmall,
                ),
              ],
            ),
          ),
          IconButton(
            tooltip: 'More for ${song.title}',
            icon: const Icon(Icons.more_vert_rounded),
            onPressed: () => unawaited(showSongActions(context, song)),
          ),
        ],
      ),
    );
  }
}

class _ArtworkPanel extends StatelessWidget {
  const new({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        final size = (constraints.biggest.shortestSide - 48).clamp(
          120.0,
          420.0,
        );
        return Center(
          child: DecoratedBox(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(32),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.28),
                  blurRadius: 40,
                  offset: const Offset(0, 18),
                ),
              ],
            ),
            child: Hero(
              tag: MiniPlayer.heroTag,
              child: ArtworkImage.song(song, size: size, radius: 32),
            ),
          ),
        );
      },
    );
  }
}

class _TitleRow extends ConsumerWidget {
  const new({required this.song});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final favorite = ref.watch(isFavoriteProvider(song.id));
    return Padding(
      padding: const EdgeInsets.fromLTRB(24, 8, 12, 0),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  song.title,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.headlineSmall,
                ),
                const SizedBox(height: 2),
                Text(
                  song.artist,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: theme.textTheme.titleMedium?.copyWith(
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
          Semantics(
            toggled: favorite,
            child: IconButton(
              iconSize: 28,
              tooltip: favorite
                  ? 'Remove from favourites'
                  : 'Add to favourites',
              color: favorite ? theme.colorScheme.primary : null,
              icon: Icon(
                favorite
                    ? Icons.favorite_rounded
                    : Icons.favorite_border_rounded,
              ),
              onPressed: () => unawaited(
                ref.read(favoritesProvider.notifier).toggle(song.id),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _BottomBar extends StatelessWidget {
  const new({required this.showLyrics, required this.onToggleLyrics});

  final bool showLyrics;
  final VoidCallback onToggleLyrics;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 4, 16, 12),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          TextButton.icon(
            onPressed: onToggleLyrics,
            icon: Icon(showLyrics ? Icons.image_rounded : Icons.lyrics_rounded),
            label: Text(showLyrics ? 'Artwork' : 'Lyrics'),
          ),
          TextButton.icon(
            onPressed: () => unawaited(showQueueSheet(context)),
            icon: const Icon(Icons.queue_music_rounded),
            label: const Text('Queue'),
          ),
        ],
      ),
    );
  }
}

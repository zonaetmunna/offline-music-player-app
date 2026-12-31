import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/widgets/empty_state.dart';
import 'package:ondule/features/library/domain/song.dart';
import 'package:ondule/features/lyrics/application/lyrics_providers.dart';
import 'package:ondule/features/lyrics/domain/lyrics.dart';
import 'package:ondule/features/lyrics/presentation/synced_lyrics_list.dart';
import 'package:ondule/features/player/application/player_providers.dart';

/// Lyrics for [song]: karaoke-style when time-coded, plain text otherwise,
/// and an opt-in LRCLIB lookup when nothing is on the phone.
class LyricsView extends ConsumerWidget {
  const new({required this.song, super.key});

  final Song song;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final state = ref.watch(lyricsProvider(song));
    final controller = ref.read(lyricsProvider(song).notifier);
    return state.when(
      loading: () => const Center(
        child: CircularProgressIndicator(semanticsLabel: 'Loading lyrics'),
      ),
      error: (error, _) => EmptyState(
        icon: Icons.wifi_off_rounded,
        title: 'Couldn’t reach LRCLIB',
        message: 'Check your connection and try again. ($error)',
        action: FilledButton(
          onPressed: () => unawaited(controller.fetchOnline()),
          child: const Text('Try again'),
        ),
      ),
      data: (data) => switch (data.lyrics) {
        SyncedLyrics(:final lines, :final origin) => _WithOrigin(
          origin: origin,
          child: SyncedLyricsList(
            lines: lines,
            onSeek: (time) =>
                unawaited(ref.read(playerControllerProvider).seek(time)),
          ),
        ),
        PlainLyrics(:final text, :final origin) => _WithOrigin(
          origin: origin,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(28, 16, 28, 24),
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleMedium
                  ?.copyWith(height: 1.7),
            ),
          ),
        ),
        InstrumentalTrack() => const EmptyState(
          icon: Icons.piano_rounded,
          title: 'Instrumental',
          message: 'This track has no words. Enjoy the music.',
        ),
        NoLyrics() when data.searchedOnline => const EmptyState(
          icon: Icons.search_off_rounded,
          title: 'No lyrics found',
          message:
              'LRCLIB has nothing for this song yet. You can drop a .lrc file '
              'with the same name next to the song.',
        ),
        NoLyrics() => EmptyState(
          icon: Icons.lyrics_outlined,
          title: 'No lyrics on this phone',
          message:
              'Look them up once on LRCLIB. Only the title, artist, album and '
              'length are sent, and the result is saved on this phone.',
          action: FilledButton.icon(
            onPressed: () => unawaited(controller.fetchOnline()),
            icon: const Icon(Icons.travel_explore_rounded),
            label: const Text('Find lyrics online'),
          ),
        ),
      },
    );
  }
}

class _WithOrigin extends StatelessWidget {
  const new({required this.child, this.origin});

  final Widget child;
  final LyricsOrigin? origin;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Column(
      children: [
        Expanded(child: child),
        if (origin != null)
          Padding(
            padding: const EdgeInsets.only(top: 4),
            child: Text(
              origin!.label,
              style: theme.textTheme.labelSmall?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          ),
      ],
    );
  }
}

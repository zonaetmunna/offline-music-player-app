import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/widgets/empty_state.dart';
import 'package:ondule/core/widgets/wave_mark.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/library/presentation/albums_tab.dart';
import 'package:ondule/features/library/presentation/artists_tab.dart';
import 'package:ondule/features/library/presentation/songs_tab.dart';
import 'package:ondule/features/library/presentation/widgets/library_search_field.dart';

class LibraryScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final library = ref.watch(libraryControllerProvider);
    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: DefaultTabController(
          length: 3,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _Masthead(),
              Expanded(
                child: library.when(
                  skipLoadingOnRefresh: false,
                  loading: () => const _Loading(),
                  error: (error, _) => EmptyState(
                    icon: Icons.error_outline_rounded,
                    title: 'Couldn’t read your music',
                    message: 'Something went wrong while scanning: $error',
                    action: FilledButton(
                      onPressed: () => unawaited(
                        ref.read(libraryControllerProvider.notifier).rescan(),
                      ),
                      child: const Text('Try again'),
                    ),
                  ),
                  data: (snapshot) => snapshot.isEmpty
                      ? EmptyState(
                          title: 'No songs yet',
                          message:
                              'Ondule plays music files saved on this phone. '
                              'Copy MP3, FLAC, M4A or OGG files into the Music '
                              'or Download folder, then rescan.',
                          action: FilledButton.icon(
                            onPressed: () => unawaited(
                              ref
                                  .read(libraryControllerProvider.notifier)
                                  .rescan(),
                            ),
                            icon: const Icon(Icons.refresh_rounded),
                            label: const Text('Rescan library'),
                          ),
                        )
                      : const _LibraryTabs(),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _Masthead extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 4),
      child: Row(
        children: [
          WaveMark(size: 30, color: theme.colorScheme.primary),
          const SizedBox(width: 10),
          Semantics(
            header: true,
            child: Text('Ondule', style: theme.textTheme.headlineMedium),
          ),
        ],
      ),
    );
  }
}

class _LibraryTabs extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return const Column(
      children: [
        Padding(
          padding: EdgeInsets.fromLTRB(16, 8, 16, 4),
          child: LibrarySearchField(),
        ),
        TabBar(
          isScrollable: true,
          padding: EdgeInsets.symmetric(horizontal: 8),
          tabs: [
            Tab(text: 'Songs'),
            Tab(text: 'Albums'),
            Tab(text: 'Artists'),
          ],
        ),
        Expanded(
          child: TabBarView(children: [SongsTab(), AlbumsTab(), ArtistsTab()]),
        ),
      ],
    );
  }
}

class _Loading extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Semantics(
        liveRegion: true,
        label: 'Reading your library',
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const SizedBox.square(
              dimension: 36,
              child: CircularProgressIndicator(strokeWidth: 3),
            ),
            const SizedBox(height: 16),
            Text(
              'Reading your library…',
              style: Theme.of(context).textTheme.bodyLarge,
            ),
          ],
        ),
      ),
    );
  }
}

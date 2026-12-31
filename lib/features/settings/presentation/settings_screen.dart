import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/format/duration_format.dart';
import 'package:ondule/core/widgets/wave_mark.dart';
import 'package:ondule/features/library/application/library_providers.dart';
import 'package:ondule/features/lyrics/application/lyrics_providers.dart';
import 'package:ondule/features/settings/application/settings_providers.dart';
import 'package:ondule/features/settings/domain/theme_preference.dart';

class SettingsScreen extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final preference = ref.watch(themePreferenceProvider);
    final version = ref.watch(appVersionProvider).value ?? '…';
    final messenger = ScaffoldMessenger.of(context);

    void say(String message) => messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));

    Future<void> rescan() async {
      say('Rescanning…');
      await ref.read(libraryControllerProvider.notifier).rescan();
      final count = ref.read(libraryControllerProvider).value?.songs.length;
      say(
        count == null ? 'Rescan failed' : 'Found ${pluralize(count, 'song')}',
      );
    }

    Future<void> clearLyrics() async {
      final ok = await showDialog<bool>(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Clear lyrics cache?'),
          content: const Text(
            'Lyrics saved from LRCLIB will be removed from this phone. '
            'Lyrics files next to your songs are not touched.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(context).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(context).pop(true),
              child: const Text('Clear'),
            ),
          ],
        ),
      );
      if (ok != true) return;
      final removed = await ref.read(lyricsRepositoryProvider).clearCache();
      ref.invalidate(lyricsProvider);
      say('Removed ${pluralize(removed, 'saved lyric')}');
    }

    return Scaffold(
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.only(bottom: 32),
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 8),
              child: Semantics(
                header: true,
                child: Text('Settings', style: theme.textTheme.headlineMedium),
              ),
            ),
            const _Section('Appearance'),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: SegmentedButton<ThemePreference>(
                showSelectedIcon: false,
                segments: [
                  for (final p in ThemePreference.values)
                    ButtonSegment(
                      value: p,
                      label: Text(p.label),
                      icon: Icon(switch (p) {
                        ThemePreference.system => Icons.brightness_auto_rounded,
                        ThemePreference.light => Icons.light_mode_rounded,
                        ThemePreference.dark => Icons.dark_mode_rounded,
                      }),
                    ),
                ],
                selected: {preference},
                onSelectionChanged: (s) => unawaited(
                  ref.read(themePreferenceProvider.notifier).select(s.first),
                ),
              ),
            ),
            const _Section('Library'),
            ListTile(
              leading: const Icon(Icons.refresh_rounded),
              title: const Text('Rescan library'),
              subtitle: const Text('Pick up songs you added or removed'),
              onTap: () => unawaited(rescan()),
            ),
            ListTile(
              leading: const Icon(Icons.lyrics_outlined),
              title: const Text('Clear lyrics cache'),
              subtitle: const Text('Forget lyrics saved from LRCLIB'),
              onTap: () => unawaited(clearLyrics()),
            ),
            const _Section('About'),
            ListTile(
              leading: const Icon(Icons.info_outline_rounded),
              title: const Text('Version'),
              subtitle: Text(version),
            ),
            const ListTile(
              leading: Icon(Icons.shield_outlined),
              title: Text('Privacy'),
              subtitle: Text(
                'Works offline. No account, no ads, no tracking. The only '
                'network request is the LRCLIB lyrics lookup you start.',
              ),
            ),
            ListTile(
              leading: const Icon(Icons.description_outlined),
              title: const Text('Open-source licences'),
              onTap: () => showLicensePage(
                context: context,
                applicationName: 'Ondule',
                applicationVersion: version,
                applicationIcon: Padding(
                  padding: const EdgeInsets.all(12),
                  child: WaveMark(size: 48, color: theme.colorScheme.primary),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Section extends StatelessWidget {
  const new(this.label);

  final String label;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 24, 20, 8),
      child: Semantics(
        header: true,
        child: Text(
          label.toUpperCase(),
          style: theme.textTheme.labelMedium?.copyWith(
            letterSpacing: 1.6,
            fontWeight: FontWeight.w700,
            color: theme.colorScheme.primary,
          ),
        ),
      ),
    );
  }
}

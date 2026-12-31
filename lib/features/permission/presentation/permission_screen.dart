import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/widgets/wave_mark.dart';
import 'package:ondule/features/permission/application/audio_access_controller.dart';
import 'package:ondule/features/permission/domain/audio_access.dart';

class PermissionScreen extends ConsumerWidget {
  const new({required this.access, super.key});

  final AudioAccess access;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final blocked = access == AudioAccess.blocked;
    final controller = ref.read(audioAccessProvider.notifier);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 28, vertical: 32),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 440),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  WaveMark(size: 64, color: scheme.primary),
                  const SizedBox(height: 32),
                  Semantics(
                    header: true,
                    child: Text(
                      blocked
                          ? 'Music access is turned off'
                          : 'Your music, right here',
                      style: theme.textTheme.displaySmall,
                    ),
                  ),
                  const SizedBox(height: 16),
                  Text(
                    blocked
                        ? 'Ondule can’t see your songs until you allow it. '
                              'Open settings, tap Permissions, then Music and '
                              'audio, and choose Allow.'
                        : 'Ondule plays the songs already saved on this phone. '
                              'To find them it needs permission to read audio '
                              'files. Nothing is uploaded and there is no '
                              'account.',
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: scheme.onSurfaceVariant,
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: 32),
                  SizedBox(
                    width: double.infinity,
                    child: FilledButton.icon(
                      onPressed: () => unawaited(
                        blocked
                            ? controller.openSystemSettings()
                            : controller.request(),
                      ),
                      icon: Icon(
                        blocked
                            ? Icons.settings_rounded
                            : Icons.library_music_rounded,
                      ),
                      label: Text(
                        blocked ? 'Open settings' : 'Allow access to music',
                      ),
                    ),
                  ),
                  if (blocked) ...[
                    const SizedBox(height: 8),
                    SizedBox(
                      width: double.infinity,
                      child: TextButton(
                        onPressed: () => unawaited(controller.refresh()),
                        child: const Text('I’ve allowed it'),
                      ),
                    ),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/core/widgets/wave_mark.dart';
import 'package:ondule/features/permission/application/audio_access_controller.dart';
import 'package:ondule/features/permission/domain/audio_access.dart';
import 'package:ondule/features/permission/presentation/permission_screen.dart';

/// Shows [child] once audio access is granted; otherwise explains why the
/// app needs it. Re-checks when the user comes back from system settings.
class PermissionGate extends ConsumerStatefulWidget {
  const new({required this.child, super.key});

  final Widget child;

  @override
  ConsumerState<PermissionGate> createState() => _PermissionGateState();
}

class _PermissionGateState extends ConsumerState<PermissionGate> {
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    _lifecycle = AppLifecycleListener(
      onResume: () =>
          unawaited(ref.read(audioAccessProvider.notifier).refresh()),
    );
  }

  @override
  void dispose() {
    _lifecycle.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final access = ref.watch(audioAccessProvider);
    return access.when(
      loading: () => const _Splash(),
      error: (_, _) => const PermissionScreen(access: AudioAccess.denied),
      data: (value) => value == AudioAccess.granted
          ? widget.child
          : PermissionScreen(access: value),
    );
  }
}

class _Splash extends StatelessWidget {
  const new();

  @override
  Widget build(BuildContext context) => Scaffold(
    body: Center(
      child: WaveMark(size: 64, color: Theme.of(context).colorScheme.primary),
    ),
  );
}

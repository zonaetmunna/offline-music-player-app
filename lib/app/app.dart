import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:ondule/app/home_shell.dart';
import 'package:ondule/app/theme/app_theme.dart';
import 'package:ondule/features/permission/presentation/permission_gate.dart';
import 'package:ondule/features/settings/application/settings_providers.dart';

class OnduleApp extends ConsumerWidget {
  const new({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final preference = ref.watch(themePreferenceProvider);
    return MaterialApp(
      title: 'Ondule',
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      themeMode: preference.mode,
      home: const PermissionGate(child: HomeShell()),
    );
  }
}

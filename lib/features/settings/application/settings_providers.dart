import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:ondule/features/settings/data/settings_store.dart';
import 'package:ondule/features/settings/domain/theme_preference.dart';
import 'package:package_info_plus/package_info_plus.dart';

final settingsStoreProvider = Provider<SettingsStore>(
  (ref) => throw UnimplementedError('settingsStoreProvider not bound'),
);

final themePreferenceProvider =
    NotifierProvider<ThemePreferenceController, ThemePreference>(
      ThemePreferenceController.new,
    );

class ThemePreferenceController extends Notifier<ThemePreference> {
  @override
  ThemePreference build() => ref.watch(settingsStoreProvider).readTheme();

  Future<void> select(ThemePreference preference) async {
    state = preference;
    await ref.read(settingsStoreProvider).writeTheme(preference);
  }
}

final appVersionProvider = FutureProvider<String>((ref) async {
  final info = await PackageInfo.fromPlatform();
  return '${info.version} (${info.buildNumber})';
});

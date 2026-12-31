import 'package:ondule/core/storage/key_value_store.dart';
import 'package:ondule/features/settings/domain/theme_preference.dart';

class SettingsStore {
  new(this._store);

  final KeyValueStore _store;
  static const _themeKey = 'settings.theme';

  ThemePreference readTheme() =>
      ThemePreference.values.asNameMap()[_store.getString(_themeKey)] ??
      ThemePreference.system;

  Future<void> writeTheme(ThemePreference preference) =>
      _store.setString(_themeKey, preference.name);
}

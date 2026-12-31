import 'package:material_ui/material_ui.dart';

enum ThemePreference {
  system('System'),
  light('Light'),
  dark('Dark');

  new(this.label);
  final String label;

  ThemeMode get mode => switch (this) {
    ThemePreference.system => ThemeMode.system,
    ThemePreference.light => ThemeMode.light,
    ThemePreference.dark => ThemeMode.dark,
  };
}

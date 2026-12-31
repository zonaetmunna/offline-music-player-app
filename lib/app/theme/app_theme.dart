import 'package:material_ui/material_ui.dart';
import 'package:ondule/app/theme/palette.dart';

abstract final class AppTheme {
  static const displayFamily = 'Fraunces';
  static const bodyFamily = 'DMSans';

  static ThemeData light() => _build(
    ColorScheme.fromSeed(
      seedColor: Palette.ember,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    ).copyWith(
      primary: Palette.emberDeep,
      onPrimary: Colors.white,
      secondary: Palette.plum,
      tertiary: Palette.seaGlass,
      surface: Palette.paper,
      onSurface: Palette.ink,
      onSurfaceVariant: Palette.inkSoft,
      surfaceContainerLowest: Colors.white,
      surfaceContainerLow: const Color(0xFFF2EBE1),
      surfaceContainer: Palette.paperDeep,
      surfaceContainerHigh: Palette.paperHigh,
      surfaceContainerHighest: const Color(0xFFDCCFBE),
    ),
  );

  static ThemeData dark() => _build(
    ColorScheme.fromSeed(
      seedColor: Palette.ember,
      brightness: Brightness.dark,
      dynamicSchemeVariant: DynamicSchemeVariant.fidelity,
    ).copyWith(
      primary: Palette.emberGlow,
      onPrimary: const Color(0xFF3B1205),
      secondary: Palette.lilac,
      tertiary: Palette.foam,
      surface: Palette.night,
      onSurface: Palette.mist,
      onSurfaceVariant: Palette.mistSoft,
      surfaceContainerLowest: const Color(0xFF100D15),
      surfaceContainerLow: const Color(0xFF1A1521),
      surfaceContainer: Palette.nightRaised,
      surfaceContainerHigh: Palette.nightHigh,
      surfaceContainerHighest: const Color(0xFF352C40),
    ),
  );

  /// Applies Ondule's type and component styling to any colour scheme, so
  /// the Now Playing screen can swap in a scheme taken from artwork.
  static ThemeData fromScheme(ColorScheme scheme) => _build(scheme);

  static ThemeData _build(ColorScheme scheme) {
    final base = ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      fontFamily: bodyFamily,
      scaffoldBackgroundColor: scheme.surface,
      visualDensity: VisualDensity.standard,
      materialTapTargetSize: MaterialTapTargetSize.padded,
    );
    final text = _textTheme(base.textTheme, scheme);
    return base.copyWith(
      textTheme: text,
      appBarTheme: AppBarTheme(
        backgroundColor: scheme.surface,
        surfaceTintColor: Colors.transparent,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: text.titleLarge,
      ),
      navigationBarTheme: NavigationBarThemeData(
        height: 68,
        backgroundColor: scheme.surfaceContainerLow,
        indicatorColor: scheme.primary.withValues(alpha: 0.16),
        surfaceTintColor: Colors.transparent,
        labelTextStyle: WidgetStatePropertyAll(
          text.labelMedium?.copyWith(fontWeight: FontWeight.w500),
        ),
      ),
      listTileTheme: ListTileThemeData(
        contentPadding: const EdgeInsets.symmetric(horizontal: 20),
        minVerticalPadding: 10,
        titleTextStyle: text.bodyLarge?.copyWith(fontWeight: FontWeight.w500),
        subtitleTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onSurfaceVariant,
        ),
        iconColor: scheme.onSurfaceVariant,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
          textStyle: text.labelLarge?.copyWith(fontWeight: FontWeight.w700),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          minimumSize: const Size(64, 48),
          shape: const StadiumBorder(),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: scheme.surfaceContainer,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 18,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(28),
          borderSide: BorderSide.none,
        ),
      ),
      tabBarTheme: TabBarThemeData(
        labelStyle: text.titleSmall?.copyWith(fontWeight: FontWeight.w700),
        unselectedLabelStyle: text.titleSmall,
        labelColor: scheme.onSurface,
        unselectedLabelColor: scheme.onSurfaceVariant,
        indicatorColor: scheme.primary,
        indicatorSize: TabBarIndicatorSize.label,
        dividerColor: Colors.transparent,
        tabAlignment: TabAlignment.start,
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        showDragHandle: true,
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: scheme.surfaceContainerLow,
        surfaceTintColor: Colors.transparent,
        titleTextStyle: text.headlineSmall,
      ),
      snackBarTheme: SnackBarThemeData(
        behavior: SnackBarBehavior.floating,
        backgroundColor: scheme.inverseSurface,
        contentTextStyle: text.bodyMedium?.copyWith(
          color: scheme.onInverseSurface,
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      ),
      sliderTheme: SliderThemeData(
        trackHeight: 4,
        activeTrackColor: scheme.primary,
        inactiveTrackColor: scheme.onSurface.withValues(alpha: 0.14),
        thumbColor: scheme.primary,
        overlayColor: scheme.primary.withValues(alpha: 0.12),
        thumbShape: const RoundSliderThumbShape(enabledThumbRadius: 7),
      ),
      popupMenuTheme: PopupMenuThemeData(
        color: scheme.surfaceContainerHigh,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      pageTransitionsTheme: const PageTransitionsTheme(
        builders: {
          TargetPlatform.android: FadeForwardsPageTransitionsBuilder(),
        },
      ),
    );
  }

  static TextTheme _textTheme(TextTheme base, ColorScheme scheme) {
    TextStyle? display(TextStyle? style, double spacing) => style?.copyWith(
      fontFamily: displayFamily,
      fontWeight: FontWeight.w600,
      letterSpacing: spacing,
      color: scheme.onSurface,
      height: 1.1,
    );
    return base.copyWith(
      displayLarge: display(base.displayLarge, -1.5),
      displayMedium: display(base.displayMedium, -1.2),
      displaySmall: display(base.displaySmall, -0.8),
      headlineLarge: display(base.headlineLarge, -0.6),
      headlineMedium: display(base.headlineMedium, -0.4),
      headlineSmall: display(base.headlineSmall, -0.2),
      titleLarge: display(base.titleLarge, -0.1),
    );
  }
}

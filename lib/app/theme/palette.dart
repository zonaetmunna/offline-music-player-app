import 'package:material_ui/material_ui.dart';

/// Ondule's colours: warm paper by day, plum ink by night, an ember accent
/// that reads like a low sun over water.
abstract final class Palette {
  static const ember = Color(0xFFE0603A);

  // Light
  static const paper = Color(0xFFF7F2EA);
  static const paperDeep = Color(0xFFEDE4D8);
  static const paperHigh = Color(0xFFE5DACB);
  static const ink = Color(0xFF1E1724);
  static const inkSoft = Color(0xFF5C5163);
  static const emberDeep = Color(0xFFB3441F);
  static const plum = Color(0xFF65507F);
  static const seaGlass = Color(0xFF2D7369);

  // Dark
  static const night = Color(0xFF15111B);
  static const nightRaised = Color(0xFF1F1927);
  static const nightHigh = Color(0xFF2A2234);
  static const mist = Color(0xFFF1E9E1);
  static const mistSoft = Color(0xFFB9ADBE);
  static const emberGlow = Color(0xFFFF9C73);
  static const lilac = Color(0xFFCDBBF2);
  static const foam = Color(0xFF8FD6C9);

  /// Hues for artwork placeholders, picked by song id so a song always gets
  /// the same tile.
  static const tileHues = <Color>[
    Color(0xFFE0603A),
    Color(0xFF65507F),
    Color(0xFF2D7369),
    Color(0xFFB0813A),
    Color(0xFF9B4462),
    Color(0xFF3E5F8A),
  ];
}

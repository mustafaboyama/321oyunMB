import 'package:flutter/widgets.dart';

/// Neutral placeholder palette — the product's final visual identity has
/// not been confirmed (see `docs/unresolved-decisions.md`). A pitch-green
/// primary keeps the football theme recognizable without committing to a
/// specific brand mark or logo.
final class AppColors {
  const AppColors._();

  static const Color pitchGreen = Color(0xFF1E8F5F);
  static const Color pitchGreenDark = Color(0xFF14663F);
  static const Color pitchGreenLight = Color(0xFF54C48A);

  static const Color navy = Color(0xFF10182B);
  static const Color charcoal = Color(0xFF1F2430);
  static const Color slate = Color(0xFF4B5563);
  static const Color mist = Color(0xFFE5E7EB);
  static const Color cloud = Color(0xFFF3F4F6);
  static const Color white = Color(0xFFFFFFFF);

  static const Color amber = Color(0xFFE0A63C);
  static const Color red = Color(0xFFD64545);
  static const Color blue = Color(0xFF3B82C4);

  static const List<Color> avatarPalette = [
    Color(0xFF1E8F5F),
    Color(0xFF3B82C4),
    Color(0xFFE0A63C),
    Color(0xFFB65FCF),
    Color(0xFFD64545),
    Color(0xFF14B8A6),
    Color(0xFF6366F1),
    Color(0xFFEA580C),
  ];
}

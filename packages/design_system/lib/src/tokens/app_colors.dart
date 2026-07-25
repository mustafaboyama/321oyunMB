import 'package:flutter/widgets.dart';

/// Central brand palette: an off-white/mint light theme with a single
/// green brand family and near-black ink for primary actions and text
/// (see `docs/unresolved-decisions.md` for the game-UI direction this
/// replaced the earlier neutral placeholder palette with).
final class AppColors {
  const AppColors._();

  // Warm cream rather than a green-tinted off-white — the green family
  // (primaryGreen/primaryGreenDark/surfaceMint) already carries the
  // "football pitch" feel; the base background reads more like a
  // forest-green wash than cream if it leans green too (user feedback).
  static const Color background = Color(0xFFFAF6EF);
  static const Color backgroundSecondary = Color(0xFFF3ECDD);
  static const Color surface = Color(0xFFFFFFFF);
  static const Color surfaceMint = Color(0xFFDDF3E3);

  static const Color primaryGreen = Color(0xFF43B66A);
  static const Color primaryGreenDark = Color(0xFF258C4B);

  static const Color ink = Color(0xFF0C1411);
  static const Color textPrimary = Color(0xFF111714);
  static const Color textSecondary = Color(0xFF657069);
  static const Color border = Color(0xFFD5E0D7);

  static const Color error = Color(0xFFD9534F);
  static const Color warning = Color(0xFFE3A73E);
  static const Color success = Color(0xFF2E9F5A);
  static const Color disabled = Color(0xFFB9C4BC);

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

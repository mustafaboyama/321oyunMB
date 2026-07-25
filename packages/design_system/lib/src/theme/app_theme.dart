import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

/// Dark-mode-only surface tone: `AppColors` intentionally only defines the
/// light palette (spec: off-white/mint background family), so dark mode
/// derives its own near-black elevated surface here rather than reusing a
/// brand color as a card background.
const Color _darkSurface = Color(0xFF16211C);

final class AppTheme {
  const AppTheme._();

  static ThemeData light() => _base(
    brightness: Brightness.light,
    background: AppColors.background,
    surface: AppColors.surface,
    onSurface: AppColors.textPrimary,
  );

  static ThemeData dark() => _base(
    brightness: Brightness.dark,
    background: AppColors.ink,
    surface: _darkSurface,
    onSurface: AppColors.surface,
  );

  static ThemeData _base({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color onSurface,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.primaryGreen,
      onPrimary: AppColors.surface,
      secondary: AppColors.primaryGreenDark,
      onSecondary: AppColors.surface,
      error: AppColors.error,
      onError: AppColors.surface,
      surface: surface,
      onSurface: onSurface,
    );

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: background,
      textTheme: TextTheme(
        displayLarge: AppTypography.displayLarge.copyWith(color: onSurface),
        headlineMedium: AppTypography.headline.copyWith(color: onSurface),
        titleMedium: AppTypography.title.copyWith(color: onSurface),
        bodyMedium: AppTypography.body.copyWith(color: onSurface),
        bodyLarge: AppTypography.bodyStrong.copyWith(color: onSurface),
        // Left unset, this role silently fell back to Flutter's default
        // Typography (black87/white70 depending on brightness) instead of
        // an app token — the direct cause of the register-screen
        // readability bug (consent-sentence and marketing-option text).
        bodySmall: AppTypography.caption.copyWith(color: onSurface),
        labelSmall: AppTypography.caption,
        labelLarge: AppTypography.button,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primaryGreen,
          foregroundColor: AppColors.surface,
          // A finite minimum width (not Size.fromHeight's implicit
          // infinite width) — full-width call-to-action buttons still get
          // their width from a `Column(crossAxisAlignment: stretch)`
          // ancestor; a button embedded in a `Row` needs to size to its
          // own content instead, or every sibling gets crushed (caught
          // via a real browser run — see docs/testing.md).
          minimumSize: const Size(64, 48),
          padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppTypography.button,
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: AppColors.primaryGreen,
          // A finite minimum width (not Size.fromHeight's implicit
          // infinite width) — full-width call-to-action buttons still get
          // their width from a `Column(crossAxisAlignment: stretch)`
          // ancestor; a button embedded in a `Row` needs to size to its
          // own content instead, or every sibling gets crushed (caught
          // via a real browser run — see docs/testing.md).
          minimumSize: const Size(64, 48),
          side: const BorderSide(color: AppColors.primaryGreen),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppTypography.button,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.light
            ? AppColors.surface
            : _darkSurface,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.primaryGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.error),
        ),
      ),
      cardTheme: CardThemeData(
        color: surface,
        elevation: 0,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      ),
      visualDensity: VisualDensity.standard,
    );
  }
}

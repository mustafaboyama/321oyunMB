import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import '../tokens/app_spacing.dart';
import '../tokens/app_typography.dart';

final class AppTheme {
  const AppTheme._();

  static ThemeData light() => _base(
    brightness: Brightness.light,
    background: AppColors.cloud,
    surface: AppColors.white,
    onSurface: AppColors.navy,
  );

  static ThemeData dark() => _base(
    brightness: Brightness.dark,
    background: AppColors.navy,
    surface: AppColors.charcoal,
    onSurface: AppColors.white,
  );

  static ThemeData _base({
    required Brightness brightness,
    required Color background,
    required Color surface,
    required Color onSurface,
  }) {
    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: AppColors.pitchGreen,
      onPrimary: AppColors.white,
      secondary: AppColors.blue,
      onSecondary: AppColors.white,
      error: AppColors.red,
      onError: AppColors.white,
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
        labelSmall: AppTypography.caption,
        labelLarge: AppTypography.button,
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.pitchGreen,
          foregroundColor: AppColors.white,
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
          foregroundColor: AppColors.pitchGreen,
          // A finite minimum width (not Size.fromHeight's implicit
          // infinite width) — full-width call-to-action buttons still get
          // their width from a `Column(crossAxisAlignment: stretch)`
          // ancestor; a button embedded in a `Row` needs to size to its
          // own content instead, or every sibling gets crushed (caught
          // via a real browser run — see docs/testing.md).
          minimumSize: const Size(64, 48),
          side: const BorderSide(color: AppColors.pitchGreen),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: AppTypography.button,
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.light
            ? AppColors.white
            : AppColors.charcoal,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.md,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.mist),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.mist),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.pitchGreen, width: 2),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: AppColors.red),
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

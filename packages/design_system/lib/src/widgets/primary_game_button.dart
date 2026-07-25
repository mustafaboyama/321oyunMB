import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import 'game_button_base.dart';

/// The high-emphasis "hero" call-to-action used on game-flavored screens
/// (e.g. welcome's "Create account"): near-black fill, white label, a
/// light drop shadow, and a brief press-scale. For everyday form/screen
/// actions elsewhere in the app, use `PrimaryButton` instead — this is
/// specifically the marketing-weight variant.
class PrimaryGameButton extends StatelessWidget {
  const PrimaryGameButton({
    required this.label,
    required this.onPressed,
    this.isLoading = false,
    this.hasError = false,
    this.icon,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final bool isLoading;
  final bool hasError;
  final IconData? icon;

  @override
  Widget build(BuildContext context) {
    return GameButtonBase(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      hasError: hasError,
      icon: icon,
      backgroundColor: AppColors.ink,
      foregroundColor: Colors.white,
      boxShadow: [
        BoxShadow(
          color: AppColors.ink.withValues(alpha: 0.22),
          blurRadius: 16,
          offset: const Offset(0, 8),
        ),
      ],
    );
  }
}

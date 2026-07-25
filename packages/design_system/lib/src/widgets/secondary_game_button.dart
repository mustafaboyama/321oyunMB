import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';
import 'game_button_base.dart';

/// The secondary counterpart to [PrimaryGameButton] (e.g. welcome's
/// "Sign in"): a soft mint fill, thin dark border, and dark label — same
/// sizing and press behavior as the primary action.
class SecondaryGameButton extends StatelessWidget {
  const SecondaryGameButton({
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
      backgroundColor: AppColors.surfaceMint,
      foregroundColor: AppColors.ink,
      border: Border.all(color: AppColors.ink, width: 1.4),
      boxShadow: const [],
    );
  }
}

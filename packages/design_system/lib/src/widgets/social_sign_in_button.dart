import 'package:flutter/material.dart';

import 'game_button_base.dart';

/// A federated (Google/Apple/...) sign-in button sharing the exact same
/// height, corner radius, press/loading/disabled mechanics as
/// [PrimaryGameButton]/[SecondaryGameButton] (spec: consistent sizing
/// across every auth button), but with caller-supplied colors and a
/// [leading] brand mark instead of a fixed palette — Google's button must
/// be white with a dark label and thin border, Apple's must be black with
/// a white label, per each platform's own brand guidelines.
class SocialSignInButton extends StatelessWidget {
  const SocialSignInButton({
    required this.label,
    required this.onPressed,
    required this.leading,
    required this.backgroundColor,
    required this.foregroundColor,
    this.borderColor,
    this.isLoading = false,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Widget leading;
  final Color backgroundColor;
  final Color foregroundColor;
  final Color? borderColor;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    return GameButtonBase(
      label: label,
      onPressed: onPressed,
      isLoading: isLoading,
      leading: leading,
      backgroundColor: backgroundColor,
      foregroundColor: foregroundColor,
      border: borderColor == null
          ? null
          : Border.all(color: borderColor!, width: 1),
      boxShadow: const [],
    );
  }
}

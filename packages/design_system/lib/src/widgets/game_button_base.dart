import 'package:flutter/material.dart';

import '../tokens/app_colors.dart';

/// Shared press/scale/loading/disabled mechanics for [PrimaryGameButton]
/// and [SecondaryGameButton] — not exported; both public widgets configure
/// this with their own colors.
class GameButtonBase extends StatefulWidget {
  const GameButtonBase({
    required this.label,
    required this.onPressed,
    required this.backgroundColor,
    required this.foregroundColor,
    required this.boxShadow,
    this.border,
    this.isLoading = false,
    this.hasError = false,
    this.icon,
    this.leading,
    super.key,
  });

  final String label;
  final VoidCallback? onPressed;
  final Color backgroundColor;
  final Color foregroundColor;
  final List<BoxShadow> boxShadow;
  final BoxBorder? border;
  final bool isLoading;
  final bool hasError;
  final IconData? icon;

  /// A pre-built leading widget (e.g. a multi-color brand mark like the
  /// Google "G" that can't be represented as a single-color [IconData])
  /// rendered as-is, with no [foreground] tint applied. Takes precedence
  /// over [icon] when both are supplied.
  final Widget? leading;

  @override
  State<GameButtonBase> createState() => _GameButtonBaseState();
}

class _GameButtonBaseState extends State<GameButtonBase> {
  bool _pressed = false;

  bool get _enabled => widget.onPressed != null && !widget.isLoading;

  void _setPressed(bool value) {
    if (_pressed == value) return;
    setState(() => _pressed = value);
  }

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;
    final isDisabled = !_enabled && !widget.isLoading;
    final background = isDisabled
        ? AppColors.disabled
        : widget.hasError
        ? AppColors.error
        : widget.backgroundColor;
    // The disabled fill is a light neutral regardless of variant, so the
    // label needs a fixed dark tone here rather than each variant's usual
    // foreground color (which can be white, and would fail contrast on a
    // light disabled background).
    final foreground = isDisabled
        ? AppColors.ink.withValues(alpha: 0.5)
        : widget.foregroundColor;

    return Semantics(
      button: true,
      enabled: _enabled,
      label: widget.label,
      child: GestureDetector(
        onTapDown: _enabled ? (_) => _setPressed(true) : null,
        onTapCancel: () => _setPressed(false),
        onTapUp: (_) => _setPressed(false),
        onTap: _enabled ? widget.onPressed : null,
        child: AnimatedScale(
          scale: _pressed ? 0.97 : 1,
          duration: reduceMotion
              ? Duration.zero
              : const Duration(milliseconds: 100),
          curve: Curves.easeOut,
          child: AnimatedContainer(
            duration: reduceMotion
                ? Duration.zero
                : const Duration(milliseconds: 150),
            width: double.infinity,
            constraints: const BoxConstraints(minHeight: 56),
            padding: const EdgeInsets.symmetric(horizontal: 20),
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(16),
              border: widget.hasError
                  ? Border.all(color: AppColors.error, width: 1.5)
                  : widget.border,
              boxShadow: _enabled && !_pressed ? widget.boxShadow : const [],
            ),
            child: widget.isLoading
                ? SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      color: foreground,
                    ),
                  )
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      if (widget.leading != null) ...[
                        widget.leading!,
                        const SizedBox(width: 10),
                      ] else if (widget.icon != null) ...[
                        Icon(widget.icon, color: foreground, size: 18),
                        const SizedBox(width: 8),
                      ],
                      Flexible(
                        child: Text(
                          widget.label,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: TextStyle(
                            color: foreground,
                            fontWeight: FontWeight.w700,
                            fontSize: 16,
                          ),
                        ),
                      ),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

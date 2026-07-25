import 'package:flutter/material.dart';

/// Shared text field used by every form in the app so validation error
/// styling, spacing, and semantics stay consistent.
///
/// When [obscureText] is true, a leading-icon-free show/hide suffix button
/// is rendered automatically (no separate flag needed) so every password
/// field in the app gets the toggle for free.
class AppTextField extends StatefulWidget {
  const AppTextField({
    required this.label,
    this.controller,
    this.focusNode,
    this.errorText,
    this.obscureText = false,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.onChanged,
    this.enabled = true,
    this.semanticsLabel,
    this.suffixIcon,
    this.showLabel,
    this.hideLabel,
    super.key,
  });

  final String label;
  final TextEditingController? controller;

  /// Passed straight through to the underlying [TextField] — needed when
  /// an ancestor (e.g. [Autocomplete]'s `fieldViewBuilder`) supplies its
  /// own focus node to manage.
  final FocusNode? focusNode;
  final String? errorText;
  final bool obscureText;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;
  final ValueChanged<String>? onChanged;
  final bool enabled;
  final String? semanticsLabel;

  /// Custom trailing widget. Ignored when [obscureText] is true — that
  /// case always shows the show/hide toggle instead.
  final Widget? suffixIcon;

  /// Accessibility labels for the show/hide toggle button, e.g. "Show
  /// password" / "Hide password" — passed in already localized rather
  /// than hardcoded here, since this package has no localization
  /// dependency (see `docs/architecture.md`). Only used when
  /// [obscureText] is true; `null` omits the tooltip/semantic label.
  final String? showLabel;
  final String? hideLabel;

  @override
  State<AppTextField> createState() => _AppTextFieldState();
}

class _AppTextFieldState extends State<AppTextField> {
  late bool _obscured = widget.obscureText;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      label: widget.semanticsLabel ?? widget.label,
      textField: true,
      child: TextField(
        controller: widget.controller,
        focusNode: widget.focusNode,
        obscureText: widget.obscureText && _obscured,
        keyboardType: widget.keyboardType,
        textInputAction: widget.textInputAction,
        autofillHints: widget.autofillHints,
        onChanged: widget.onChanged,
        enabled: widget.enabled,
        decoration: InputDecoration(
          labelText: widget.label,
          errorText: widget.errorText,
          suffixIcon: widget.obscureText
              ? IconButton(
                  icon: Icon(
                    _obscured
                        ? Icons.visibility_outlined
                        : Icons.visibility_off_outlined,
                  ),
                  tooltip: _obscured ? widget.showLabel : widget.hideLabel,
                  onPressed: () => setState(() => _obscured = !_obscured),
                )
              : widget.suffixIcon,
        ),
      ),
    );
  }
}

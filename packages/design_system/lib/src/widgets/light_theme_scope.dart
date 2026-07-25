import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Forces [AppTheme.light] for [child] regardless of the app's ambient
/// `themeMode` — used only by the pre-auth screens whose `GameBackground`
/// decoration is light-only by design (Welcome/Login/Register). Dark mode
/// applies everywhere else; wiring it up would otherwise mix a dark
/// `Theme` on top of that always-light background (see `GameApp`'s doc
/// comment on why `game_app.dart` used to force the whole app light).
class LightThemeScope extends StatelessWidget {
  const LightThemeScope({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) =>
      Theme(data: AppTheme.light(), child: child);
}

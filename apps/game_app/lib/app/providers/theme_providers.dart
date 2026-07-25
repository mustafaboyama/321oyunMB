import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core_providers.dart';

/// Persisted theme-mode choice (Light / Dark / Use system) — same
/// persisted-preference shape as `LocaleController`. Defaults to
/// [ThemeMode.light] until a stored choice loads — deliberately **not**
/// [ThemeMode.system]: the app's established light-mint/off-white/black/
/// green identity must stay the out-of-the-box experience for every user
/// regardless of their OS's dark-mode preference. Dark mode is strictly
/// opt-in via Settings, never auto-applied.
final class ThemeModeController extends AsyncNotifier<ThemeMode> {
  static const _key = 'game_app.theme_mode';

  @override
  Future<ThemeMode> build() async {
    final raw = await ref.watch(keyValueStoreProvider).read(_key);
    return switch (raw) {
      'light' => ThemeMode.light,
      'dark' => ThemeMode.dark,
      'system' => ThemeMode.system,
      _ => ThemeMode.light,
    };
  }

  Future<void> select(ThemeMode mode) async {
    state = AsyncData(mode);
    await ref.read(keyValueStoreProvider).write(_key, mode.name);
  }
}

final themeModeControllerProvider =
    AsyncNotifierProvider<ThemeModeController, ThemeMode>(
      ThemeModeController.new,
    );

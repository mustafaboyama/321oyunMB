import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import 'providers/daily_game_providers.dart';
import 'providers/locale_providers.dart';
import 'providers/theme_providers.dart';
import 'router/app_router.dart';

class GameApp extends ConsumerStatefulWidget {
  const GameApp({super.key});

  @override
  ConsumerState<GameApp> createState() => _GameAppState();
}

class _GameAppState extends ConsumerState<GameApp> with WidgetsBindingObserver {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  /// Re-checks the Günün Oyunu's cached "today" whenever the app returns
  /// to the foreground — the case spec explicitly calls out: "Kullanıcı
  /// uygulamayı gece 00.00'dan sonra açık tutuyorsa günün oyunu uygun
  /// lifecycle/focus kontrolüyle yenilensin."
  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed) {
      invalidateDailyGameIfDayChanged(ref);
    }
  }

  @override
  Widget build(BuildContext context) {
    final router = ref.watch(appRouterProvider);
    final localeTag = ref.watch(localeControllerProvider).value;
    final locale = localeTag == null
        ? null
        : SupportedLocales.findByTag(localeTag.value)?.toFlutterLocale();
    // Light, not system — matches `ThemeModeController`'s own default;
    // this fallback only ever applies for the brief instant before the
    // persisted choice finishes loading.
    final themeMode =
        ref.watch(themeModeControllerProvider).value ?? ThemeMode.light;

    return MaterialApp.router(
      onGenerateTitle: (context) => AppLocalizations.of(context).appName,
      debugShowCheckedModeBanner: false,
      theme: AppTheme.light(),
      darkTheme: AppTheme.dark(),
      // The pre-auth screens' `GameBackground` decoration is light-only
      // by design (see `LightThemeScope`, applied on the `/welcome`,
      // `/register`, and `/sign-in` routes specifically) — following the
      // OS's dark-mode setting here would otherwise mix a dark `Theme`
      // on top of that always-light background there, the exact bug
      // this used to be hardcoded light everywhere to avoid. Every other
      // route now follows the user's real `themeMode` choice.
      themeMode: themeMode,
      routerConfig: router,
      locale: locale,
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
    );
  }
}

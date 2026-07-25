import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/theme_providers.dart';
import 'package:game_app/features/settings/presentation/screens/settings_screen.dart';
import 'package:localization/localization.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('defaults to Light (never system) until a choice is stored — the '
      "app's design must not silently follow the OS's dark-mode preference", (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrapWithTestApp(container, const SettingsScreen()));
    await tester.pumpAndSettle();

    expect(container.read(themeModeControllerProvider).value, ThemeMode.light);
  });

  testWidgets('selecting Dark persists the choice', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrapWithTestApp(container, const SettingsScreen()));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.tap(find.text(l10n.settingsThemeDark));
    await tester.pumpAndSettle();

    expect(container.read(themeModeControllerProvider).value, ThemeMode.dark);
  });

  testWidgets('the theme options are all present', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrapWithTestApp(container, const SettingsScreen()));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.settingsThemeLight), findsOneWidget);
    expect(find.text(l10n.settingsThemeDark), findsOneWidget);
    expect(find.text(l10n.settingsThemeSystem), findsOneWidget);
  });
}

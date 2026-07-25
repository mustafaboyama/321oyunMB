import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/app/providers/energy_providers.dart';
import 'package:game_app/features/home/presentation/widgets/game_mode_selector.dart';
import 'package:localization/localization.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('defaults to Unranked and shows each mode\'s energy cost', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, const Scaffold(body: GameModeSelector())),
    );
    await tester.pumpAndSettle();

    expect(
      container.read(matchModeSelectionControllerProvider).value,
      MatchMode.unranked,
    );
    expect(find.text('2'), findsOneWidget);
    expect(find.text('4'), findsOneWidget);
  });

  testWidgets('tapping Ranked switches and persists the selection', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, const Scaffold(body: GameModeSelector())),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.tap(find.text(l10n.homeModeRanked));
    await tester.pumpAndSettle();

    expect(
      container.read(matchModeSelectionControllerProvider).value,
      MatchMode.ranked,
    );

    // Remembered across a fresh read of the same underlying store (spec:
    // last-chosen mode may be remembered).
    final store = container.read(keyValueStoreProvider);
    expect(await store.read('game_app.match_mode_selection'), 'ranked');
  });
}

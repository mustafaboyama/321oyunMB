import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/app/widget_keys.dart';
import 'package:game_app/features/tournament/presentation/screens/tournament_screen.dart';
import 'package:localization/localization.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('a guest is offered registration instead of tournament data', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, const TournamentScreen()),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.authGateTitle), findsOneWidget);
    expect(find.byKey(tournamentJoinButtonKey), findsNothing);
  });

  testWidgets(
    'an authenticated user sees their ticket total, Tournament Elo, and a '
    'disabled join button labeled "coming soon"',
    (tester) async {
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(
        wrapWithTestApp(container, const TournamentScreen()),
      );
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      // Fresh user: 3 free daily tickets, 1000 baseline Tournament Elo.
      expect(find.text('3'), findsOneWidget);
      expect(find.text('1000'), findsOneWidget);

      final joinButton = tester.widget<PrimaryButton>(
        find.byKey(tournamentJoinButtonKey),
      );
      expect(joinButton.onPressed, isNull, reason: 'must be disabled');
      expect(find.text(l10n.commonComingSoon), findsWidgets);
    },
  );
}

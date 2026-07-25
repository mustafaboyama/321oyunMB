import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/games/missing_club/presentation/controllers/missing_club_controller.dart';
import 'package:game_app/features/games/missing_club/presentation/screens/missing_club_screen.dart';
import 'package:localization/localization.dart';

import '../../../helpers/test_provider_scope.dart';

void main() {
  Widget wrap(ProviderContainer container) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const MissingClubScreen(),
    ),
  );

  Future<void> dismissStartOverlay(WidgetTester tester) async {
    await tester.pump(StartCountdownOverlay.stepDuration * 4);
    await tester.pump();
  }

  testWidgets('shows a redacted "?" slot and 4 option cards, with the '
      'ring not ticking until the start overlay dismisses', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container));
    await tester.pump();
    expect(find.byType(StartCountdownOverlay), findsOneWidget);
    expect(find.byType(CircularCountdownRing), findsNothing);
    expect(find.text('?'), findsOneWidget);

    await dismissStartOverlay(tester);

    expect(find.byType(StartCountdownOverlay), findsNothing);
    expect(find.byType(CircularCountdownRing), findsOneWidget);
    expect(find.byType(AppCard), findsNWidgets(4));
  });

  testWidgets('tapping the correct option scores it as correct', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container));
    await tester.pump();
    await dismissStartOverlay(tester);

    final question = container
        .read(missingClubControllerProvider)
        .value!
        .question;
    final correctTeam = question.options.firstWhere(
      (team) => team.internalId == question.correctTeamId,
    );

    await tester.tap(find.text(correctTeam.name));
    await tester.pumpAndSettle();

    final result = container.read(missingClubControllerProvider).value!;
    expect(result.isAnswered, isTrue);
    expect(result.result!.isCorrect, isTrue);
  });

  testWidgets('tapping a wrong option scores it as incorrect', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container));
    await tester.pump();
    await dismissStartOverlay(tester);

    final question = container
        .read(missingClubControllerProvider)
        .value!
        .question;
    final wrongTeam = question.options.firstWhere(
      (team) => team.internalId != question.correctTeamId,
    );

    await tester.tap(find.text(wrongTeam.name));
    await tester.pumpAndSettle();

    final result = container.read(missingClubControllerProvider).value!;
    expect(result.isAnswered, isTrue);
    expect(result.result!.isCorrect, isFalse);
  });

  testWidgets('letting the ring run out locks the round at 0 points', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container));
    await tester.pump();
    await dismissStartOverlay(tester);

    await tester.pump(missingClubTimeLimit + const Duration(seconds: 1));

    final result = container.read(missingClubControllerProvider).value!;
    expect(result.isAnswered, isTrue);
    expect(result.result!.points, 0);
  });
}

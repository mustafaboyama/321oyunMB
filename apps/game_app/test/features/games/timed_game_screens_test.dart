import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/games/career_breakpoint/presentation/controllers/career_breakpoint_controller.dart';
import 'package:game_app/features/games/career_breakpoint/presentation/screens/career_breakpoint_screen.dart';
import 'package:game_app/features/games/one_club_players/presentation/controllers/one_club_players_controller.dart';
import 'package:game_app/features/games/one_club_players/presentation/screens/one_club_players_screen.dart';
import 'package:game_app/features/games/transfer_detective/presentation/screens/transfer_detective_screen.dart';
import 'package:localization/localization.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  Widget wrap(ProviderContainer container, Widget child) =>
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp(
          theme: AppTheme.light(),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: child,
        ),
      );

  testWidgets(
    'Career Breakpoint: the start countdown shows first (the ring not '
    'ticking yet), then finishing it starts the ring, and letting the '
    "ring run out locks the question at 0 points, the same 'no answer' "
    'outcome a submitted zero would give',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(wrap(container, const CareerBreakpointScreen()));
      await tester.pump();

      expect(find.byType(StartCountdownOverlay), findsOneWidget);
      expect(find.byType(CircularCountdownRing), findsNothing);

      await tester.pump(StartCountdownOverlay.stepDuration * 4);
      expect(find.byType(StartCountdownOverlay), findsNothing);
      expect(find.byType(CircularCountdownRing), findsOneWidget);

      final state = container.read(careerBreakpointControllerProvider).value!;
      expect(state.isSubmitted, isFalse);

      await tester.pump(careerBreakpointTimeLimit + const Duration(seconds: 1));

      final timedOut = container
          .read(careerBreakpointControllerProvider)
          .value!;
      expect(timedOut.isSubmitted, isTrue);
      expect(timedOut.result!.points, 0);
      expect(timedOut.result!.isCorrect, isFalse);
    },
  );

  testWidgets('One-Club Players: the start countdown shows first (the ring not '
      'ticking yet), then finishing it starts the 3-second ring — letting '
      'it run out scores 0 without the player tapping Yes/No', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container, const OneClubPlayersScreen()));
    await tester.pump();

    expect(find.byType(StartCountdownOverlay), findsOneWidget);
    expect(find.byType(CircularCountdownRing), findsNothing);

    await tester.pump(StartCountdownOverlay.stepDuration * 4);
    expect(find.byType(StartCountdownOverlay), findsNothing);
    expect(find.byType(CircularCountdownRing), findsOneWidget);

    await tester.pump(oneClubPlayersTimeLimit + const Duration(seconds: 1));

    final timedOut = container.read(oneClubPlayersControllerProvider).value!;
    expect(timedOut.isAnswered, isTrue);
    expect(timedOut.result!.points, 0);
  });

  testWidgets('Transfer Detective: the start countdown shows on top of the '
      '(untimed, no ring) reorderable list, then dismisses', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container, const TransferDetectiveScreen()));
    await tester.pump();

    expect(find.byType(StartCountdownOverlay), findsOneWidget);
    expect(find.byType(CircularCountdownRing), findsNothing);

    await tester.pump(StartCountdownOverlay.stepDuration * 4);
    await tester.pumpAndSettle();

    expect(find.byType(StartCountdownOverlay), findsNothing);
    expect(find.byType(ReorderableListView), findsOneWidget);
  });
}

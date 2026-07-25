import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/games/team_intersection/presentation/controllers/team_intersection_controller.dart';
import 'package:game_app/features/games/team_intersection/presentation/screens/team_intersection_screen.dart';
import 'package:localization/localization.dart';

import '../../../helpers/test_provider_scope.dart';

void main() {
  Widget wrap(ProviderContainer container) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const TeamIntersectionScreen(),
    ),
  );

  Future<void> dismissStartOverlay(WidgetTester tester) async {
    await tester.pump(StartCountdownOverlay.stepDuration * 4);
    await tester.pump();
  }

  testWidgets('shows 5 club chips and a countdown ring once the start '
      'overlay dismisses', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container));
    await tester.pump();
    expect(find.byType(StartCountdownOverlay), findsOneWidget);

    await dismissStartOverlay(tester);

    expect(find.byType(StartCountdownOverlay), findsNothing);
    expect(find.byType(CircularCountdownRing), findsOneWidget);
    expect(find.byType(TeamCrestPlaceholder), findsNWidgets(5));
  });

  testWidgets(
    'submitting the known best answer scores it as correct and reveals '
    'the match count',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(wrap(container));
      await tester.pump();
      await dismissStartOverlay(tester);

      final question = container
          .read(teamIntersectionControllerProvider)
          .value!
          .question;

      // The Autocomplete's options overlay is anchored to the text
      // field's on-screen position — ensure it (and thus the overlay) is
      // actually within the viewport before typing into it.
      final textField = find.byType(TextField);
      await tester.ensureVisible(textField);
      await tester.enterText(textField, question.bestAnswerPlayerName);
      await tester.pumpAndSettle();

      final option = find.text(question.bestAnswerPlayerName).last;
      await tester.tap(option);
      await tester.pumpAndSettle();

      final submitButton = find.byType(PrimaryButton).last;
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      final result = container.read(teamIntersectionControllerProvider).value!;
      expect(result.isAnswered, isTrue);
      expect(result.matchCount, question.bestMatchCount);
      expect(result.result!.isCorrect, isTrue);
    },
  );

  testWidgets('letting the ring run out locks the round at 0 points without a '
      'submission', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container));
    await tester.pump();
    await dismissStartOverlay(tester);

    await tester.pump(teamIntersectionTimeLimit + const Duration(seconds: 1));

    final result = container.read(teamIntersectionControllerProvider).value!;
    expect(result.isAnswered, isTrue);
    expect(result.result!.points, 0);
    expect(result.matchCount, 0);
  });
}

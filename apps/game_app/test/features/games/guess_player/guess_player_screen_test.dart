import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/games/guess_player/presentation/controllers/guess_player_controller.dart';
import 'package:game_app/features/games/guess_player/presentation/screens/guess_player_screen.dart';
import 'package:localization/localization.dart';

import '../../../helpers/test_provider_scope.dart';

void main() {
  Widget wrap(ProviderContainer container) => UncontrolledProviderScope(
    container: container,
    child: MaterialApp(
      theme: AppTheme.light(),
      localizationsDelegates: AppLocalizations.localizationsDelegates,
      supportedLocales: AppLocalizations.supportedLocales,
      home: const GuessPlayerScreen(),
    ),
  );

  Future<void> dismissStartOverlay(WidgetTester tester) async {
    await tester.pump(StartCountdownOverlay.stepDuration * 4);
    await tester.pump();
  }

  testWidgets('starts with exactly one clue revealed, and no ring timer '
      '(this game is untimed)', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container));
    await tester.pump();
    await dismissStartOverlay(tester);

    expect(find.byType(AppCard), findsOneWidget);
    expect(find.byType(CircularCountdownRing), findsNothing);

    final state = container.read(guessPlayerControllerProvider).value!;
    expect(state.revealedClueCount, 1);
  });

  testWidgets(
    'revealing a clue costs nothing until a guess is submitted, and adds '
    'one more clue card each time',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(wrap(container));
      await tester.pump();
      await dismissStartOverlay(tester);

      await tester.tap(find.byType(SecondaryButton));
      await tester.pumpAndSettle();

      expect(find.byType(AppCard), findsNWidgets(2));
      final state = container.read(guessPlayerControllerProvider).value!;
      expect(state.revealedClueCount, 2);
      expect(state.isAnswered, isFalse);
    },
  );

  testWidgets(
    'submitting the correct player scores based on how many clues were '
    'revealed, and the button becomes "reveal answer" once all 5 clues '
    'are shown',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);

      await tester.pumpWidget(wrap(container));
      await tester.pump();
      await dismissStartOverlay(tester);

      // Reveal all remaining clues (clue 1 is already shown).
      for (var i = 0; i < 4; i++) {
        final revealButton = find.byType(SecondaryButton);
        await tester.ensureVisible(revealButton);
        await tester.tap(revealButton);
        await tester.pumpAndSettle();
      }
      final beforeSubmit = container.read(guessPlayerControllerProvider).value!;
      expect(beforeSubmit.allCluesRevealed, isTrue);
      expect(find.text('Reveal answer'), findsOneWidget);

      final correctName = beforeSubmit.question.player.fullName;
      // The Autocomplete's options overlay is anchored to the text
      // field's on-screen position — after scrolling to reveal 4 extra
      // clue cards, the field itself can now be off-screen, which would
      // anchor the overlay off-screen too and make the option below
      // untappable. Scroll the field back into view first.
      final textField = find.byType(TextField);
      await tester.ensureVisible(textField);
      await tester.enterText(textField, correctName);
      await tester.pumpAndSettle();
      await tester.tap(find.text(correctName).last);
      await tester.pumpAndSettle();

      final submitButton = find.byType(PrimaryButton).last;
      await tester.ensureVisible(submitButton);
      await tester.tap(submitButton);
      await tester.pumpAndSettle();

      final result = container.read(guessPlayerControllerProvider).value!;
      expect(result.isAnswered, isTrue);
      expect(result.result!.isCorrect, isTrue);
      // 5 clues revealed -> the lowest tier, 100 points.
      expect(result.result!.points, 100);
    },
  );

  testWidgets('giving up scores 0 and reveals the answer', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrap(container));
    await tester.pump();
    await dismissStartOverlay(tester);

    for (var i = 0; i < 4; i++) {
      final revealButton = find.byType(SecondaryButton);
      await tester.ensureVisible(revealButton);
      await tester.tap(revealButton);
      await tester.pumpAndSettle();
    }

    final giveUpButton = find.byType(SecondaryButton);
    await tester.ensureVisible(giveUpButton);
    await tester.tap(giveUpButton);
    await tester.pumpAndSettle();

    final result = container.read(guessPlayerControllerProvider).value!;
    expect(result.isAnswered, isTrue);
    expect(result.result!.points, 0);
    expect(result.result!.isCorrect, isFalse);
  });
}

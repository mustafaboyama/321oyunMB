import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/onboarding/presentation/screens/tutorial_screen.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('shows step 1 of 10 and advances on Next', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, TutorialScreen(onFinished: () {})),
    );
    await tester.pumpAndSettle();

    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.text('Welcome to the catalogue'), findsOneWidget);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('2 / 10'), findsOneWidget);
  });

  testWidgets('skipping finishes the tutorial immediately', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    var finished = false;

    await tester.pumpWidget(
      wrapWithTestApp(
        container,
        TutorialScreen(onFinished: () => finished = true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Skip tutorial'));
    await tester.pumpAndSettle();

    expect(finished, isTrue);
  });

  testWidgets('Back is hidden on the first step and appears afterward', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, TutorialScreen(onFinished: () {})),
    );
    await tester.pumpAndSettle();

    expect(find.text('Back'), findsNothing);

    await tester.tap(find.text('Next'));
    await tester.pumpAndSettle();

    expect(find.text('Back'), findsOneWidget);
  });
}

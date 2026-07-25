import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // The overlay's own decorative ring runs a perpetual, slow rotation
  // (see `_ringController`), so `pumpAndSettle` (which waits for zero
  // scheduled frames) would time out here by design. Pump a bounded
  // number of frames instead — mirrors the same workaround used for
  // `GameBackground`-hosting screens elsewhere in this app.
  Future<void> settle(WidgetTester tester) async {
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  Widget wrap(VoidCallback onFinished) => MaterialApp(
    home: Scaffold(
      body: Stack(
        children: [
          StartCountdownOverlay(onFinished: onFinished, goLabel: 'GO!'),
        ],
      ),
    ),
  );

  testWidgets('steps through 3, 2, 1, then the go label, then calls '
      'onFinished exactly once', (tester) async {
    var finishedCount = 0;
    await tester.pumpWidget(wrap(() => finishedCount++));

    expect(find.text('3'), findsOneWidget);

    await tester.pump(StartCountdownOverlay.stepDuration);
    expect(find.text('2'), findsOneWidget);

    await tester.pump(StartCountdownOverlay.stepDuration);
    expect(find.text('1'), findsOneWidget);

    await tester.pump(StartCountdownOverlay.stepDuration);
    expect(find.text('GO!'), findsOneWidget);
    expect(finishedCount, 0);

    await tester.pump(StartCountdownOverlay.stepDuration);
    expect(finishedCount, 1);

    // No further callbacks or pending timers after finishing.
    await settle(tester);
    expect(finishedCount, 1);
  });

  testWidgets('with reduced motion, finishes immediately without ever '
      'showing a countdown digit', (tester) async {
    var finishedCount = 0;
    tester.platformDispatcher.accessibilityFeaturesTestValue =
        const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);

    await tester.pumpWidget(wrap(() => finishedCount++));
    await tester.pump();

    expect(find.text('3'), findsNothing);
    expect(finishedCount, 1);
  });
}

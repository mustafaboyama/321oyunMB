import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Widget wrap(Widget child) => MaterialApp(
    home: Scaffold(body: Center(child: child)),
  );

  testWidgets('shows the whole remaining seconds in the center', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const CircularCountdownRing(
          remaining: Duration(seconds: 42),
          total: Duration(seconds: 60),
        ),
      ),
    );

    expect(find.text('42'), findsOneWidget);
  });

  testWidgets('rounds a fractional remaining duration down to whole seconds', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const CircularCountdownRing(
          remaining: Duration(milliseconds: 9800),
          total: Duration(seconds: 60),
        ),
      ),
    );

    expect(find.text('9'), findsOneWidget);
  });

  testWidgets('the seconds text turns red at exactly the 10-second threshold', (
    tester,
  ) async {
    await tester.pumpWidget(
      wrap(
        const CircularCountdownRing(
          remaining: Duration(seconds: 11),
          total: Duration(seconds: 60),
        ),
      ),
    );
    final aboveThreshold = tester.widget<Text>(find.text('11'));
    expect(aboveThreshold.style?.color, isNot(AppColors.error));

    await tester.pumpWidget(
      wrap(
        const CircularCountdownRing(
          remaining: Duration(seconds: 10),
          total: Duration(seconds: 60),
        ),
      ),
    );
    final atThreshold = tester.widget<Text>(find.text('10'));
    expect(atThreshold.style?.color, AppColors.error);
  });

  testWidgets('does not throw when total is zero', (tester) async {
    await tester.pumpWidget(
      wrap(
        const CircularCountdownRing(
          remaining: Duration.zero,
          total: Duration.zero,
        ),
      ),
    );

    expect(tester.takeException(), isNull);
    expect(find.text('0'), findsOneWidget);
  });
}

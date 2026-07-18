import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  testWidgets('Avatar renders initials from a two-word display name', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Avatar(displayName: 'Mustafa Boyama', seed: '5831047296'),
      ),
    );

    expect(find.text('MB'), findsOneWidget);
  });

  testWidgets('Avatar renders a single initial for a one-word name', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Avatar(displayName: 'Guest', seed: 'guest'),
      ),
    );

    expect(find.text('G'), findsOneWidget);
  });

  testWidgets('Avatar is identical color for the same seed', (tester) async {
    Color colorOf(Widget avatar) {
      final element = find.byType(CircleAvatar);
      return tester.widget<CircleAvatar>(element).backgroundColor!;
    }

    await tester.pumpWidget(
      const MaterialApp(
        home: Avatar(displayName: 'A', seed: 'seed-1'),
      ),
    );
    final first = colorOf(const Avatar(displayName: 'A', seed: 'seed-1'));

    await tester.pumpWidget(
      const MaterialApp(
        home: Avatar(displayName: 'A', seed: 'seed-1'),
      ),
    );
    final second = colorOf(const Avatar(displayName: 'A', seed: 'seed-1'));

    expect(first, second);
  });
}

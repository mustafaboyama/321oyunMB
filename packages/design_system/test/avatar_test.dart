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

  testWidgets('a preset avatarUrl renders that preset\'s icon, not initials', (
    tester,
  ) async {
    final preset = avatarPresets.first;
    await tester.pumpWidget(
      MaterialApp(
        home: Avatar(
          displayName: 'Mustafa Boyama',
          seed: 'seed-1',
          avatarUrl: 'preset:${preset.id}',
        ),
      ),
    );

    expect(find.byIcon(preset.icon), findsOneWidget);
    expect(find.text('MB'), findsNothing);
  });

  testWidgets('an unrecognized preset id falls back to initials', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Avatar(
          displayName: 'Mustafa Boyama',
          seed: 'seed-1',
          avatarUrl: 'preset:does-not-exist',
        ),
      ),
    );

    expect(find.text('MB'), findsOneWidget);
  });

  testWidgets('a corrupted data: URL falls back to initials instead of '
      'crashing', (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: Avatar(
          displayName: 'Mustafa Boyama',
          seed: 'seed-1',
          avatarUrl: 'data:image/png;base64,not-valid-base64!!!',
        ),
      ),
    );

    expect(find.text('MB'), findsOneWidget);
  });
}

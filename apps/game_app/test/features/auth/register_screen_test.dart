import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/auth/presentation/screens/register_screen.dart';

import '../../helpers/test_provider_scope.dart';

/// The screen's `GameBackground` runs a perpetual, slow decorative
/// animation, so `pumpAndSettle` (which waits for zero scheduled frames)
/// would time out here by design. Pump a bounded number of frames instead.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('renders every required registration field', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, RegisterScreen(onRegistered: () {})),
    );
    await _settle(tester);

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Nickname'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);
    expect(find.text('Country'), findsOneWidget);
    // Date of birth has been removed from the registration form entirely.
    expect(find.text('Date of birth'), findsNothing);
    // The terms/privacy sentences are split into prefix + tappable link +
    // suffix segments (spec: the link segment must be individually
    // tappable), so the link text is asserted rather than a single
    // full-sentence string.
    expect(find.text('Terms of Service'), findsOneWidget);
    expect(find.text('Privacy Policy'), findsOneWidget);
    expect(find.text('Allow marketing communications'), findsOneWidget);
    expect(find.text('Do not allow marketing communications'), findsOneWidget);
  });

  testWidgets(
    'submitting an empty form shows validation errors and does not register',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      var registered = false;

      await tester.pumpWidget(
        wrapWithTestApp(
          container,
          RegisterScreen(onRegistered: () => registered = true),
        ),
      );
      await _settle(tester);

      await tester.ensureVisible(find.text('Create account'));
      await _settle(tester);
      await tester.tap(find.text('Create account'));
      await _settle(tester);

      expect(registered, isFalse);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
    },
  );

  testWidgets(
    'marketing consent is optional — an otherwise-valid, unanswered form '
    'still registers successfully',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      var registered = false;

      await tester.pumpWidget(
        wrapWithTestApp(
          container,
          RegisterScreen(onRegistered: () => registered = true),
        ),
      );
      await _settle(tester);

      // Marketing consent radios are never touched; only the mandatory
      // fields below are filled in.
      await tester.enterText(
        find.widgetWithText(TextField, 'Email'),
        'new-user@example.com',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Nickname'),
        'New User',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Username'),
        'newuser123',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'correct-horse',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Confirm password'),
        'correct-horse',
      );
      await tester.tap(find.text('Terms of Service'));
      await _settle(tester);
      await tester.tap(find.text('Done'));
      await _settle(tester);
      await tester.tap(find.byType(Checkbox).first);
      await tester.tap(find.byType(Checkbox).last);
      await _settle(tester);

      await tester.ensureVisible(find.text('Create account'));
      await tester.tap(find.text('Create account'));
      await _settle(tester);

      expect(registered, isTrue);
    },
  );
}

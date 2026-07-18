import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/auth/presentation/screens/register_screen.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('renders every required registration field', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, RegisterScreen(onRegistered: () {})),
    );
    await tester.pumpAndSettle();

    expect(find.text('Email'), findsOneWidget);
    expect(find.text('Username'), findsOneWidget);
    expect(find.text('Display name'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Confirm password'), findsOneWidget);
    expect(find.text('Date of birth'), findsOneWidget);
    expect(find.text('Country'), findsOneWidget);
    expect(find.text('I accept the Terms of Service'), findsOneWidget);
    expect(find.text('I acknowledge the Privacy Policy'), findsOneWidget);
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
      await tester.pumpAndSettle();

      await tester.ensureVisible(find.text('Create account'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Create account'));
      await tester.pumpAndSettle();

      expect(registered, isFalse);
      expect(find.text('Enter a valid email address.'), findsOneWidget);
    },
  );
}

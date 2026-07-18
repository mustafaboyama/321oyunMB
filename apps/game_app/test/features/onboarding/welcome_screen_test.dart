import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/onboarding/presentation/screens/welcome_screen.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('renders title and all three entry actions', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    var guestTapped = false;
    var signInTapped = false;
    var registerTapped = false;

    await tester.pumpWidget(
      wrapWithTestApp(
        container,
        WelcomeScreen(
          onContinueAsGuest: () => guestTapped = true,
          onSignIn: () => signInTapped = true,
          onRegister: () => registerTapped = true,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(
      find.text('Football trivia, three rounds at a time'),
      findsOneWidget,
    );
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);

    await tester.tap(find.text('Create account'));
    expect(registerTapped, isTrue);

    await tester.tap(find.text('Sign in'));
    expect(signInTapped, isTrue);

    await tester.tap(find.text('Continue as guest'));
    await tester.pump();
    expect(guestTapped, isTrue);
  });
}

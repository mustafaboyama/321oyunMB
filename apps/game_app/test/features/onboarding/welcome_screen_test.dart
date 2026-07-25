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
    // The showcase composition runs a perpetual, slow decorative
    // animation (spec: cards/dots should keep drifting gently), so
    // `pumpAndSettle` — which waits for zero scheduled frames — would
    // time out here by design. Pump a bounded number of frames instead,
    // enough to clear the one-shot entrance transition.
    for (var i = 0; i < 10; i++) {
      await tester.pump(const Duration(milliseconds: 100));
    }

    expect(
      find.text('Turn your football knowledge into a game.'),
      findsOneWidget,
    );
    expect(find.text('Create account'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Continue as guest'), findsOneWidget);

    await tester.tap(find.text('Create account'));
    await tester.pump();
    expect(registerTapped, isTrue);

    await tester.tap(find.text('Sign in'));
    await tester.pump();
    expect(signInTapped, isTrue);

    await tester.tap(find.text('Continue as guest'));
    await tester.pump();
    expect(guestTapped, isTrue);
  });
}

import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/app/widget_keys.dart';
import 'package:game_app/features/onboarding/presentation/screens/tutorial_screen.dart';
import 'package:onboarding_domain/onboarding_domain.dart';
import 'package:shared_models/shared_models.dart';

import '../../helpers/test_provider_scope.dart';

/// The tutorial is only ever shown to an authenticated user in real
/// navigation (see `app_router.dart`'s `_redirectAuthenticated`) — signing
/// one in here so the Profile-background steps render their real,
/// authenticated content rather than the signed-out empty state.
Future<void> _signIn(ProviderContainer container) async {
  final repository = container.read(authRepositoryProvider);
  await repository.registerWithEmail(
    email: 'tutorial-test@example.com',
    password: 'correct-horse',
    profile: RegistrationProfile(
      email: 'tutorial-test@example.com',
      password: 'correct-horse',
      passwordConfirmation: 'correct-horse',
      username: 'tutorialtester',
      displayName: 'Tutorial Tester',
      countryCode: CountryCode('TR'),
      acceptedTermsOfService: true,
      acknowledgedPrivacyPolicy: true,
      marketingConsent: MarketingConsent.deny,
    ),
  );
}

/// Several tutorial-step backgrounds are real, fully-functioning screens
/// (Home, Games, Profile) whose own content loads asynchronously (e.g.
/// Home's announcements/leaderboard preview `FutureProvider`s) —
/// `pumpAndSettle` can need a few extra frames for those to resolve, and
/// unlike `GameBackground`-bearing screens elsewhere in this app none of
/// tutorial's backgrounds have a perpetual animation, so a bounded pump
/// loop is precautionary here rather than strictly required.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

void main() {
  testWidgets('shows step 1 of 10, with the real Home screen behind it, '
      'and advances on Next', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, TutorialScreen(onFinished: () {})),
    );
    await _settle(tester);

    expect(find.text('1 / 10'), findsOneWidget);
    expect(find.text('Welcome home'), findsOneWidget);
    // The step's background is the real HomeScreen, not a static image or
    // placeholder — found via its stable widget key (spec: "her tutorial
    // adımında tarif edilen gerçek ekran doğru arka plan olarak
    // görünür").
    expect(find.byKey(homeScreenKey), findsOneWidget);

    await tester.tap(find.text('Next'));
    await _settle(tester);

    expect(find.text('2 / 10'), findsOneWidget);
  });

  testWidgets('skipping finishes the tutorial immediately and records the '
      'current tutorial version as seen', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    var finished = false;

    await tester.pumpWidget(
      wrapWithTestApp(
        container,
        TutorialScreen(onFinished: () => finished = true),
      ),
    );
    await _settle(tester);

    await tester.tap(find.text('Skip tutorial'));
    await _settle(tester);

    expect(finished, isTrue);
    expect(
      await container
          .read(onboardingRepositoryProvider)
          .getLastSeenTutorialVersion(),
      kCurrentTutorialVersion,
    );
  });

  testWidgets('Back is hidden on the first step and appears afterward', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, TutorialScreen(onFinished: () {})),
    );
    await _settle(tester);

    expect(find.text('Back'), findsNothing);

    await tester.tap(find.text('Next'));
    await _settle(tester);

    expect(find.text('Back'), findsOneWidget);
  });

  testWidgets(
    'completing every step records the current tutorial version as seen',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      await _signIn(container);
      var finished = false;

      await tester.pumpWidget(
        wrapWithTestApp(
          container,
          TutorialScreen(onFinished: () => finished = true),
        ),
      );
      await _settle(tester);

      for (var i = 0; i < 10; i++) {
        await tester.tap(find.text(i == 9 ? 'Done' : 'Next'));
        await _settle(tester);
      }

      expect(finished, isTrue);
      expect(
        await container
            .read(onboardingRepositoryProvider)
            .getLastSeenTutorialVersion(),
        kCurrentTutorialVersion,
      );
    },
  );
}

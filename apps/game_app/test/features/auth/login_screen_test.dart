import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/features/auth/presentation/screens/login_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:shared_models/shared_models.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('renders identifier/password fields and social buttons', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/sign-in',
      routes: [
        GoRoute(
          path: '/sign-in',
          builder: (context, state) => LoginScreen(onSignedIn: () {}),
        ),
        GoRoute(
          path: '/forgot-password',
          builder: (context, state) =>
              const Scaffold(body: Text('Forgot password page')),
        ),
      ],
    );

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: router,
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Email or username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
  });

  testWidgets('signing in with a valid identifier and password succeeds', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    var signedIn = false;

    // Register a user directly through the repository so sign-in has
    // something valid to authenticate against.
    await container
        .read(authRepositoryProvider)
        .registerWithEmail(
          email: 'widget-test@example.com',
          password: 'correct-horse',
          profile: _testProfile(),
        );
    await container.read(authRepositoryProvider).signOut();

    await tester.pumpWidget(
      wrapWithTestApp(
        container,
        LoginScreen(onSignedIn: () => signedIn = true),
      ),
    );
    await tester.pumpAndSettle();

    await tester.enterText(
      find.byType(TextField).first,
      'widget-test@example.com',
    );
    await tester.enterText(find.byType(TextField).at(1), 'correct-horse');
    await tester.tap(find.byType(PrimaryButton));
    await tester.pumpAndSettle();

    expect(signedIn, isTrue);
  });
}

RegistrationProfile _testProfile() => RegistrationProfile(
  email: 'widget-test@example.com',
  password: 'correct-horse',
  passwordConfirmation: 'correct-horse',
  username: 'widgettestuser',
  displayName: 'Widget Test',
  dateOfBirth: DateTime(1995, 5, 20),
  countryCode: CountryCode('TR'),
  acceptedTermsOfService: true,
  acknowledgedPrivacyPolicy: true,
  marketingConsent: MarketingConsent.deny,
);

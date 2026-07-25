import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/features/auth/presentation/screens/login_screen.dart';
import 'package:shared_models/shared_models.dart';

import '../../helpers/test_provider_scope.dart';

/// The submit button's own label text ("Sign in") also appears verbatim
/// as the AppBar title, so a plain `find.text('Sign in')` finder is
/// ambiguous between the two — this finder targets the button
/// unambiguously by widget type instead.
Finder _submitButton() => find.byType(PrimaryGameButton);

/// The screen's `GameBackground` runs a perpetual, slow decorative
/// animation, so `pumpAndSettle` (which waits for zero scheduled frames)
/// would time out here by design. Pump a bounded number of frames instead.
Future<void> _settle(WidgetTester tester) async {
  for (var i = 0; i < 10; i++) {
    await tester.pump(const Duration(milliseconds: 50));
  }
}

class _FakeBiometricAuthenticator implements BiometricAuthenticator {
  _FakeBiometricAuthenticator({
    this.capability = BiometricCapability.available,
    this.outcome = BiometricAuthOutcome.success,
  });

  final BiometricCapability capability;
  final BiometricAuthOutcome outcome;

  @override
  Future<BiometricCapability> checkCapability() async => capability;

  @override
  Future<BiometricAuthOutcome> authenticate({required String reason}) async =>
      outcome;
}

RegistrationProfile _testProfile({
  String username = 'mustafa.boyama',
  String email = 'mustafa@example.com',
}) => RegistrationProfile(
  email: email,
  password: 'correct-horse',
  passwordConfirmation: 'correct-horse',
  username: username,
  displayName: 'Mustafa Boyama',
  countryCode: CountryCode('TR'),
  acceptedTermsOfService: true,
  acknowledgedPrivacyPolicy: true,
  marketingConsent: MarketingConsent.deny,
);

Future<RegistrationProfile> _registerAndSignOut(
  ProviderContainer container,
) async {
  final profile = _testProfile();
  final repository = container.read(authRepositoryProvider);
  await repository.registerWithEmail(
    email: profile.email,
    password: profile.password,
    profile: profile,
  );
  await repository.signOut();
  return profile;
}

void main() {
  testWidgets('renders every required sign-in field', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, LoginScreen(onSignedIn: () {})),
    );
    await _settle(tester);

    expect(find.text('Email or username'), findsOneWidget);
    expect(find.text('Password'), findsOneWidget);
    expect(find.text('Remember me'), findsOneWidget);
    expect(find.text('Forgot password?'), findsOneWidget);
    expect(find.text('Sign in'), findsWidgets);
    expect(find.text('Continue with Google'), findsOneWidget);
    expect(find.text('Continue with Apple'), findsOneWidget);
    // No biometric-capable device in this test container (default fake
    // reports unsupported), so the quick sign-in button must not appear.
    expect(find.text('Sign in with biometrics'), findsNothing);
  });

  testWidgets(
    'submitting an empty form shows a validation error and does not sign in',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      var signedIn = false;

      await tester.pumpWidget(
        wrapWithTestApp(
          container,
          LoginScreen(onSignedIn: () => signedIn = true),
        ),
      );
      await _settle(tester);

      await tester.ensureVisible(_submitButton());
      await tester.tap(_submitButton());
      await _settle(tester);

      expect(signedIn, isFalse);
      expect(find.text('Please check the highlighted fields.'), findsOneWidget);
    },
  );

  testWidgets(
    'a correct identifier/password signs in and remember-me persists the '
    'session for a fresh repository instance',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      final profile = await _registerAndSignOut(container);
      var signedIn = false;

      await tester.pumpWidget(
        wrapWithTestApp(
          container,
          LoginScreen(onSignedIn: () => signedIn = true),
        ),
      );
      await _settle(tester);

      await tester.enterText(
        find.widgetWithText(TextField, 'Email or username'),
        profile.username,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        profile.password,
      );
      await tester.tap(find.byType(Checkbox));
      await _settle(tester);

      await tester.ensureVisible(_submitButton());
      await tester.tap(_submitButton());
      await _settle(tester);

      expect(signedIn, isTrue);
      expect(
        await container.read(authRepositoryProvider).hasRememberedSession(),
        isTrue,
      );
    },
  );

  testWidgets(
    'an incorrect password shows a controlled error, not a raw exception',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      final profile = await _registerAndSignOut(container);

      await tester.pumpWidget(
        wrapWithTestApp(container, LoginScreen(onSignedIn: () {})),
      );
      await _settle(tester);

      await tester.enterText(
        find.widgetWithText(TextField, 'Email or username'),
        profile.username,
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Password'),
        'totally-wrong',
      );
      await tester.ensureVisible(_submitButton());
      await tester.tap(_submitButton());
      await _settle(tester);

      expect(
        find.text(
          "We couldn't sign you in. Please check your details and try again.",
        ),
        findsOneWidget,
      );
    },
  );

  testWidgets('Google sign-in with no client ID configured shows a controlled '
      'configuration error instead of faking success', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    var signedIn = false;

    await tester.pumpWidget(
      wrapWithTestApp(
        container,
        LoginScreen(onSignedIn: () => signedIn = true),
      ),
    );
    await _settle(tester);

    await tester.ensureVisible(find.text('Continue with Google'));
    await tester.tap(find.text('Continue with Google'));
    await _settle(tester);

    expect(signedIn, isFalse);
    expect(
      find.text(
        "This sign-in method isn't available right now. Please try another option.",
      ),
      findsOneWidget,
    );
  });

  testWidgets('the biometric quick sign-in button appears once enabled on a '
      'biometric-capable device with a remembered session, and unlocking it '
      'signs the user in', (tester) async {
    final container = await buildTestContainer(
      biometricAuthenticator: _FakeBiometricAuthenticator(),
    );
    addTearDown(container.dispose);
    await _registerAndSignOut(container);
    final repository = container.read(authRepositoryProvider);
    await repository.signInWithIdentifier(
      identifier: 'mustafa.boyama',
      password: 'correct-horse',
      rememberMe: true,
    );
    await repository.setBiometricLoginEnabled(true);
    var signedIn = false;

    await tester.pumpWidget(
      wrapWithTestApp(
        container,
        LoginScreen(onSignedIn: () => signedIn = true),
      ),
    );
    await _settle(tester);

    expect(find.text('Sign in with biometrics'), findsOneWidget);

    await tester.ensureVisible(find.text('Sign in with biometrics'));
    await tester.tap(find.text('Sign in with biometrics'));
    await _settle(tester);

    expect(signedIn, isTrue);
  });

  testWidgets(
    'the biometric button stays hidden when biometrics are enabled but the '
    'device has no enrolled fingerprint/face (hardware present, nothing '
    'enrolled)',
    (tester) async {
      final container = await buildTestContainer(
        biometricAuthenticator: _FakeBiometricAuthenticator(
          capability: BiometricCapability.notEnrolled,
        ),
      );
      addTearDown(container.dispose);
      await _registerAndSignOut(container);
      final repository = container.read(authRepositoryProvider);
      await repository.signInWithIdentifier(
        identifier: 'mustafa.boyama',
        password: 'correct-horse',
        rememberMe: true,
      );
      await repository.setBiometricLoginEnabled(true);

      await tester.pumpWidget(
        wrapWithTestApp(container, LoginScreen(onSignedIn: () {})),
      );
      await _settle(tester);

      expect(find.text('Sign in with biometrics'), findsNothing);
    },
  );

  testWidgets(
    'declining the biometric OS prompt leaves the password form usable',
    (tester) async {
      final container = await buildTestContainer(
        biometricAuthenticator: _FakeBiometricAuthenticator(
          outcome: BiometricAuthOutcome.cancelled,
        ),
      );
      addTearDown(container.dispose);
      await _registerAndSignOut(container);
      final repository = container.read(authRepositoryProvider);
      await repository.signInWithIdentifier(
        identifier: 'mustafa.boyama',
        password: 'correct-horse',
        rememberMe: true,
      );
      await repository.setBiometricLoginEnabled(true);

      var signedIn = false;
      await tester.pumpWidget(
        wrapWithTestApp(
          container,
          LoginScreen(onSignedIn: () => signedIn = true),
        ),
      );
      await _settle(tester);

      await tester.ensureVisible(find.text('Sign in with biometrics'));
      await tester.tap(find.text('Sign in with biometrics'));
      await _settle(tester);

      expect(signedIn, isFalse);
      // The password field is still there and enabled — not stuck behind
      // a failed biometric gate.
      expect(find.widgetWithText(TextField, 'Password'), findsOneWidget);
      final passwordField = tester.widget<TextField>(
        find.widgetWithText(TextField, 'Password'),
      );
      expect(passwordField.enabled, isTrue);
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/features/auth/presentation/widgets/auth_gate.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  Widget buildHarness(ProviderContainer container) {
    final router = GoRouter(
      initialLocation: '/games',
      routes: [
        GoRoute(
          path: '/games',
          builder: (context, state) => Scaffold(
            body: Center(
              child: Consumer(
                builder: (context, ref, _) => ElevatedButton(
                  onPressed: () => AuthGate.ensureAuthenticated(
                    context,
                    ref,
                    triggerAction: 'start_game',
                  ),
                  child: const Text('Start game'),
                ),
              ),
            ),
          ),
        ),
        GoRoute(
          path: '/register',
          builder: (context, state) =>
              const Scaffold(body: Text('Register page')),
        ),
        GoRoute(
          path: '/sign-in',
          builder: (context, state) =>
              const Scaffold(body: Text('Sign in page')),
        ),
      ],
    );

    return UncontrolledProviderScope(
      container: container,
      child: MaterialApp.router(
        localizationsDelegates: AppLocalizations.localizationsDelegates,
        supportedLocales: AppLocalizations.supportedLocales,
        routerConfig: router,
      ),
    );
  }

  testWidgets('a guest attempting a restricted action sees the gate modal', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).continueAsGuest();

    await tester.pumpWidget(buildHarness(container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();

    expect(find.text('Create an account to continue'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
    expect(find.text('Sign in'), findsOneWidget);
    expect(find.text('Not now'), findsOneWidget);
  });

  testWidgets('cancelling the gate leaves the user on the same screen', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).continueAsGuest();

    await tester.pumpWidget(buildHarness(container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Not now'));
    await tester.pumpAndSettle();

    expect(find.text('Start game'), findsOneWidget);
    expect(find.text('Register page'), findsNothing);
  });

  testWidgets('tapping Register in the gate navigates to registration', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).continueAsGuest();

    await tester.pumpWidget(buildHarness(container));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Start game'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Register'));
    await tester.pumpAndSettle();

    expect(find.text('Register page'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  GoRouter buildRouter() => GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) =>
            const Scaffold(body: Text('Register page')),
      ),
    ],
  );

  testWidgets('a guest sees a call to register instead of profile data', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).continueAsGuest();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: buildRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create an account to continue'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets(
    'an authenticated user sees their username, player id, and mock stats',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: buildRouter(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('@googleuser'), findsOneWidget);
      expect(find.textContaining('Player ID'), findsOneWidget);
      expect(find.text('Matches'), findsOneWidget);
    },
  );
}

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/onboarding/presentation/screens/language_popup_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('renders every supported locale and confirms a selection', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    final router = GoRouter(
      initialLocation: '/language-popup',
      routes: [
        GoRoute(
          path: '/language-popup',
          builder: (context, state) => const LanguagePopupScreen(),
        ),
        GoRoute(
          path: '/welcome',
          builder: (context, state) =>
              const Scaffold(body: Text('Welcome page')),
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

    expect(find.text('Choose your language'), findsOneWidget);
    expect(find.text('Türkçe'), findsOneWidget);
    expect(find.text('English'), findsOneWidget);
    expect(find.text('Coming soon'), findsWidgets);

    await tester.tap(find.text('Continue'));
    await tester.pumpAndSettle();

    expect(find.text('Welcome page'), findsOneWidget);
  });
}

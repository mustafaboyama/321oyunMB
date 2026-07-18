import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/shell/presentation/widgets/app_shell.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

GoRouter _buildRouter() => GoRouter(
  initialLocation: '/home',
  routes: [
    ShellRoute(
      builder: (context, state, child) => AppShell(child: child),
      routes: [
        GoRoute(
          path: '/home',
          builder: (context, state) => const Center(child: Text('Home body')),
        ),
        GoRoute(
          path: '/games',
          builder: (context, state) => const Center(child: Text('Games body')),
        ),
        GoRoute(
          path: '/online',
          builder: (context, state) => const Center(child: Text('Online body')),
        ),
        GoRoute(
          path: '/leaderboard',
          builder: (context, state) =>
              const Center(child: Text('Leaderboard body')),
        ),
        GoRoute(
          path: '/profile',
          builder: (context, state) =>
              const Center(child: Text('Profile body')),
        ),
      ],
    ),
  ],
);

Widget _app(Size size) => MediaQuery(
  data: MediaQueryData(size: size),
  child: MaterialApp.router(
    localizationsDelegates: AppLocalizations.localizationsDelegates,
    supportedLocales: AppLocalizations.supportedLocales,
    routerConfig: _buildRouter(),
  ),
);

void main() {
  testWidgets('mobile width shows a bottom navigation bar', (tester) async {
    await tester.pumpWidget(_app(const Size(390, 844)));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationBar), findsOneWidget);
    expect(find.byType(NavigationRail), findsNothing);
    expect(find.text('Home body'), findsOneWidget);
  });

  testWidgets('tablet width shows a navigation rail', (tester) async {
    await tester.pumpWidget(_app(const Size(800, 1024)));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.byType(NavigationBar), findsNothing);
  });

  testWidgets('desktop width shows a sidebar and navigating updates the body', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const Size(1280, 800)));
    await tester.pumpAndSettle();

    expect(find.text('Home body'), findsOneWidget);

    await tester.tap(find.text('Games'));
    await tester.pumpAndSettle();

    expect(find.text('Games body'), findsOneWidget);
  });
}

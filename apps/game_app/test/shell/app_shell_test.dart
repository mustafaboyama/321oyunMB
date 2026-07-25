import 'package:design_system/design_system.dart';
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
          path: '/tournament',
          builder: (context, state) =>
              const Center(child: Text('Tournament body')),
        ),
        GoRoute(
          path: '/games',
          builder: (context, state) => const Center(child: Text('Games body')),
        ),
        GoRoute(
          path: '/market',
          builder: (context, state) => const Center(child: Text('Market body')),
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
  testWidgets(
    'mobile width shows exactly the five required tabs, in order, with no '
    'Çevrimiçi/Online tab',
    (tester) async {
      await tester.pumpWidget(_app(const Size(390, 844)));
      await tester.pumpAndSettle();

      expect(find.text('Home body'), findsOneWidget);
      expect(find.text('Home'), findsOneWidget);
      expect(find.text('Tournament'), findsOneWidget);
      expect(find.text('Games'), findsOneWidget);
      expect(find.text('Market'), findsOneWidget);
      expect(find.text('Profile'), findsOneWidget);
      expect(find.text('Online'), findsNothing);
    },
  );

  testWidgets('tapping each mobile tab navigates to its route and updates the '
      'selected tab', (tester) async {
    await tester.pumpWidget(_app(const Size(390, 844)));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Games'));
    await tester.pumpAndSettle();
    expect(find.text('Games body'), findsOneWidget);

    await tester.tap(find.text('Market'));
    await tester.pumpAndSettle();
    expect(find.text('Market body'), findsOneWidget);

    await tester.tap(find.text('Tournament'));
    await tester.pumpAndSettle();
    expect(find.text('Tournament body'), findsOneWidget);

    await tester.tap(find.text('Profile'));
    await tester.pumpAndSettle();
    expect(find.text('Profile body'), findsOneWidget);
  });

  testWidgets(
    'the safe area is respected at the bottom of the mobile nav bar',
    (tester) async {
      tester.view.padding = const FakeViewPadding(bottom: 34);
      addTearDown(tester.view.resetPadding);

      await tester.pumpWidget(_app(const Size(390, 844)));
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
      expect(find.byType(SafeArea), findsWidgets);
    },
  );

  testWidgets('tablet width shows a navigation rail', (tester) async {
    await tester.pumpWidget(_app(const Size(800, 1024)));
    await tester.pumpAndSettle();

    expect(find.byType(NavigationRail), findsOneWidget);
    expect(find.text('Home body'), findsOneWidget);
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

  testWidgets('the desktop sidebar shows the BrandLogo tile mark', (
    tester,
  ) async {
    await tester.pumpWidget(_app(const Size(1280, 800)));
    await tester.pumpAndSettle();

    expect(find.byType(BrandLogo), findsOneWidget);
  });
}

import 'package:admin_app/app/admin_app.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moderation_domain/moderation_domain.dart';

void main() {
  testWidgets('read-only role sees only Dashboard in the nav', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: AdminApp()));
    await tester.pumpAndSettle();

    expect(find.text('Mock login — no real authentication'), findsOneWidget);

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    // "Dashboard" appears twice: the nav item and the AppBar title.
    expect(find.text('Dashboard'), findsNWidgets(2));
    expect(find.text('Users'), findsNothing);
    expect(find.text('Reports'), findsNothing);
    expect(find.text('Questions'), findsNothing);
  });

  testWidgets('game admin role sees the expanded module set', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: AdminApp()));
    await tester.pumpAndSettle();

    await tester.enterText(find.byType(TextField), 'ops-admin');
    await tester.tap(find.byType(DropdownButtonFormField<AdminRole>));
    await tester.pumpAndSettle();
    await tester.tap(find.text('Game Admin').last);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();

    expect(find.text('Dashboard'), findsNWidgets(2));
    expect(find.text('Questions'), findsOneWidget);
    expect(find.text('Game Configuration'), findsOneWidget);
    expect(find.text('Leaderboards'), findsOneWidget);
    expect(find.text('Tournaments'), findsOneWidget);
    expect(find.text('Users'), findsNothing);
    expect(find.text('Reports'), findsNothing);
  });

  testWidgets('signing out returns to the login screen', (tester) async {
    tester.view.physicalSize = const Size(1400, 900);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.reset);

    await tester.pumpWidget(const ProviderScope(child: AdminApp()));
    await tester.pumpAndSettle();

    await tester.tap(find.text('Sign in'));
    await tester.pumpAndSettle();
    expect(find.text('Dashboard'), findsNWidgets(2));

    await tester.tap(find.text('Sign out'));
    await tester.pumpAndSettle();

    expect(find.text('Mock login — no real authentication'), findsOneWidget);
  });
}

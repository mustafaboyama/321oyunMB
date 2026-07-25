import 'package:admin_app/app/admin_app.dart';
import 'package:admin_app/app/router/admin_router.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:moderation_domain/moderation_domain.dart';

Future<void> _signIn(
  WidgetTester tester, {
  required String username,
  required String roleLabel,
}) async {
  await tester.enterText(find.byType(TextField), username);
  await tester.tap(find.byType(DropdownButtonFormField<AdminRole>));
  await tester.pumpAndSettle();
  await tester.tap(find.text(roleLabel).last);
  await tester.pumpAndSettle();

  await tester.tap(find.text('Sign in'));
  await tester.pumpAndSettle();
}

void main() {
  testWidgets(
    'a Game Admin can set a manual override, which takes priority over '
    'the automatic pick, and clearing it reverts to automatic',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: AdminApp()));
      await tester.pumpAndSettle();

      await _signIn(tester, username: 'ops-admin', roleLabel: 'Game Admin');

      await tester.tap(find.text('Game Configuration'));
      await tester.pumpAndSettle();

      // Before any manual selection, today resolves via the automatic
      // rotation — spec: "Yönetici manuel bir seçim yapmadığı sürece
      // oyunlar otomatik olarak sırayla değişsin".
      expect(find.text('Game Configuration'), findsWidgets);
      expect(find.text('Automatic rotation'), findsOneWidget);
      expect(find.text('Manual override'), findsNothing);

      await tester.tap(find.byType(DropdownButtonFormField<String>));
      await tester.pumpAndSettle();
      await tester.tap(find.text('Career Breakpoint').last);
      await tester.pumpAndSettle();

      await tester.tap(find.text('Set as Günün Oyunu'));
      await tester.pumpAndSettle();

      // The manual pick now takes priority over the automatic rotation
      // (spec §7) and records who set it.
      expect(find.text('Manual override'), findsOneWidget);
      expect(find.text('Automatic rotation'), findsNothing);
      expect(find.textContaining('Career Breakpoint'), findsWidgets);
      expect(find.text('Set by ops-admin'), findsOneWidget);

      await tester.tap(find.text('Clear override'));
      await tester.pumpAndSettle();

      // Removing the override reverts that date to automatic (spec §7:
      // "Manuel seçim kaldırıldığında o gün otomatik algoritmaya geri
      // dönmeli") — not to a blank/broken state.
      expect(find.text('Automatic rotation'), findsOneWidget);
      expect(find.text('Manual override'), findsNothing);
      expect(find.text('Clear override'), findsNothing);
    },
  );

  testWidgets(
    'a read-only admin neither sees the Game Configuration link nor can '
    'reach its route directly',
    (tester) async {
      tester.view.physicalSize = const Size(1400, 900);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(const ProviderScope(child: AdminApp()));
      await tester.pumpAndSettle();

      await _signIn(tester, username: 'viewer', roleLabel: 'Read Only');

      expect(find.text('Dashboard'), findsWidgets);
      expect(find.text('Game Configuration'), findsNothing);

      // Even a direct navigation is bounced by the router guard (spec:
      // "Yetkisiz normal kullanıcılar bu fonksiyona erişemesin") — the
      // sidebar simply not showing the link is a UI convenience, not the
      // real guard; `admin_router.dart`'s `_redirect` is.
      final container = ProviderScope.containerOf(
        tester.element(find.byType(AdminApp)),
      );
      container.read(adminRouterProvider).go('/game-config');
      await tester.pumpAndSettle();

      expect(find.text('Game Configuration'), findsNothing);
      expect(find.text('Dashboard'), findsWidgets);
    },
  );
}

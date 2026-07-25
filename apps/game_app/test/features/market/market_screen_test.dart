import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/app/widget_keys.dart';
import 'package:game_app/features/market/presentation/screens/market_screen.dart';
import 'package:localization/localization.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('a guest is offered registration instead of ticket data', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(wrapWithTestApp(container, const MarketScreen()));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.authGateTitle), findsOneWidget);
    expect(find.byKey(marketTicketSectionKey), findsNothing);
  });

  testWidgets('an authenticated user sees their free/permanent/total ticket '
      'breakdown and an energy section', (tester) async {
    final container = await buildTestContainer(googleSignInConfigured: true);
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).signInWithGoogle();

    await tester.pumpWidget(wrapWithTestApp(container, const MarketScreen()));
    await tester.pumpAndSettle();

    expect(find.byKey(marketTicketSectionKey), findsOneWidget);
    // Fresh user: 3 free daily tickets, 0 permanent, 3 total.
    expect(find.text('3'), findsNWidgets(2));
    expect(find.text('0'), findsOneWidget);
    // Fresh user: full 20/20 energy.
    expect(find.text('20/20'), findsOneWidget);
  });

  testWidgets(
    'ticket packages render as "coming soon" (tournamentPurchasesEnabled '
    'is off) while energy packages show a real Buy button',
    (tester) async {
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(wrapWithTestApp(container, const MarketScreen()));
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      expect(find.text(l10n.marketTicketPackLabel(1)), findsOneWidget);
      expect(find.text(l10n.marketEnergyPackLabel(4)), findsOneWidget);
      // 3 ticket tiles, all disabled/"coming soon".
      expect(find.text(l10n.commonComingSoon), findsNWidgets(3));
      // 3 energy tiles, each with a real Buy button.
      expect(find.text(l10n.marketBuyButton), findsNWidgets(3));
    },
  );

  testWidgets('a fresh user is not Gold and can subscribe', (tester) async {
    final container = await buildTestContainer(googleSignInConfigured: true);
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).signInWithGoogle();

    await tester.pumpWidget(wrapWithTestApp(container, const MarketScreen()));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    // The Gold section is below the fold in a real ListView (a bare
    // `ListView(children:)` still lazily builds slivers by viewport, not
    // eagerly) — scroll it into view before asserting on its content.
    await tester.scrollUntilVisible(
      find.text(l10n.marketGoldSectionTitle),
      300,
    );
    expect(find.text(l10n.marketGoldInactiveLabel), findsOneWidget);
    expect(find.text(l10n.marketGoldSubscribeButton), findsOneWidget);
  });

  testWidgets(
    'subscribing to Gold flips the section from inactive to active and '
    'raises the energy cap',
    (tester) async {
      // A tall viewport rather than scroll-then-tap gymnastics — a widget
      // partly clipped at the very bottom edge of the default 800x600
      // test surface can be *found* by `scrollUntilVisible` (it only
      // requires non-zero visible area) without being fully hit-testable
      // for `tap()`.
      tester.view.physicalSize = const Size(400, 1400);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.resetPhysicalSize);
      addTearDown(tester.view.resetDevicePixelRatio);

      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(wrapWithTestApp(container, const MarketScreen()));
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.tap(find.text(l10n.marketGoldSubscribeButton));
      await tester.pumpAndSettle();

      expect(find.text(l10n.marketGoldInactiveLabel), findsNothing);
      expect(find.text(l10n.marketGoldSubscribeButton), findsNothing);
      expect(
        find.textContaining(l10n.marketGoldActiveLabel('')),
        findsOneWidget,
      );

      // The energy card reflects the raised 40 cap from the same purchase.
      expect(find.text('20/40'), findsOneWidget);
    },
  );

  testWidgets('nothing overflows on an iPhone SE-sized screen with every new '
      'purchase section (tickets, energy, Gold) rendered at once', (
    tester,
  ) async {
    final originalSize = tester.view.physicalSize;
    final originalRatio = tester.view.devicePixelRatio;
    tester.view.physicalSize = const Size(320, 3000);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(() => tester.view.physicalSize = originalSize);
    addTearDown(() => tester.view.devicePixelRatio = originalRatio);

    final container = await buildTestContainer(googleSignInConfigured: true);
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).signInWithGoogle();

    await tester.pumpWidget(wrapWithTestApp(container, const MarketScreen()));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

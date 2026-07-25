import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/games/catalogue/game_catalog.dart';
import 'package:game_app/features/games/catalogue/presentation/screens/game_catalogue_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../helpers/test_provider_scope.dart';

void main() {
  GoRouter buildRouter() => GoRouter(
    initialLocation: '/games',
    routes: [
      GoRoute(
        path: '/games',
        builder: (context, state) => const GameCatalogueScreen(),
      ),
    ],
  );

  Future<void> pumpCatalogueAtWidth(WidgetTester tester, double width) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    // A `MediaQuery` wrapper only overrides ambient *reads*; it does not
    // resize the actual root view that constrains layout. Resizing
    // `tester.view` is what makes the grid really lay out at this width.
    tester.view.physicalSize = Size(width, 852);
    tester.view.devicePixelRatio = 1.0;
    addTearDown(tester.view.resetPhysicalSize);
    addTearDown(tester.view.resetDevicePixelRatio);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          theme: AppTheme.light(),
          locale: const Locale('tr'),
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: buildRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets(
    'game cards with long Turkish titles like "Kariyer Kırılma Noktası" '
    'do not overflow on an iPhone-sized narrow screen',
    (tester) async {
      await pumpCatalogueAtWidth(tester, 393);

      expect(tester.takeException(), isNull);
      expect(find.textContaining('Kariyer'), findsOneWidget);
    },
  );

  testWidgets(
    'game cards do not overflow on a narrower iPhone SE-sized screen, '
    'falling back to a single column there',
    (tester) async {
      await pumpCatalogueAtWidth(tester, 320);

      expect(tester.takeException(), isNull);
      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 1);
    },
  );

  testWidgets(
    'renders two columns at a typical phone width, built from the real '
    'catalogue — never placeholder/fake games',
    (tester) async {
      await pumpCatalogueAtWidth(tester, 393);

      final grid = tester.widget<GridView>(find.byType(GridView));
      final delegate =
          grid.gridDelegate as SliverGridDelegateWithFixedCrossAxisCount;
      expect(delegate.crossAxisCount, 2);

      // GridView.builder is lazy — only the on-screen cards are actually
      // built. Every one of those must correspond to a real catalog
      // entry by `index`, confirming the grid is driven by `gameCatalog`
      // itself rather than any placeholder data.
      final l10n = await AppLocalizations.delegate.load(const Locale('tr'));
      final cards = tester.widgetList<GameCard>(find.byType(GameCard)).toList();
      expect(cards, isNotEmpty);
      for (final card in cards) {
        expect(card.index, isNotNull);
        expect(card.index!, inInclusiveRange(0, gameCatalog.length - 1));
        expect(card.title, gameCatalogTitle(l10n, gameCatalog[card.index!].id));
      }
    },
  );

  testWidgets(
    'a playable game with a known duration shows a duration chip; the '
    'status maps active/comingSoon correctly per catalog entry',
    (tester) async {
      await pumpCatalogueAtWidth(tester, 393);

      final cards = tester.widgetList<GameCard>(find.byType(GameCard)).toList();
      GameCard cardFor(String gameId) => cards.firstWhere(
        (c) => c.index == gameCatalog.indexWhere((e) => e.id == gameId),
      );

      final transferDetective = cardFor('transfer_detective');
      expect(transferDetective.status, GameCardStatus.active);
      expect(transferDetective.duration, const Duration(seconds: 30));

      final comingSoonEntry = cardFor('career_route');
      expect(comingSoonEntry.status, GameCardStatus.comingSoon);
    },
  );
}

import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Mirrors the narrowest column GameCatalogueScreen's
  // SliverGridDelegateWithMaxCrossAxisExtent(maxCrossAxisExtent: 280)
  // produces on an iPhone-width viewport, at the fixed height every
  // caller gives the card via GameCard.preferredHeight.
  Widget narrowCard({required String title, required String description}) {
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: 165,
            height: GameCard.preferredHeight,
            child: GameCard(
              title: title,
              description: description,
              icon: Icons.query_stats_outlined,
              statusLabel: 'Şimdi oyna',
              status: GameCardStatus.active,
              duration: const Duration(seconds: 30),
              bestScore: 150,
            ),
          ),
        ),
      ),
    );
  }

  testWidgets('a long Turkish game title does not overflow a narrow card', (
    tester,
  ) async {
    await tester.pumpWidget(
      narrowCard(
        title: 'Kariyer Kırılma Noktası',
        description: 'Kısa açıklama.',
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets(
    'a long Turkish game description does not overflow a narrow card',
    (tester) async {
      await tester.pumpWidget(
        narrowCard(
          title: 'Transfer Dedektifi',
          description:
              'Bir oyuncunun kariyer istatistiklerini olabildiğince '
              'yakın tahmin et ve rakiplerinle yarış.',
        ),
      );
      await tester.pumpAndSettle();

      expect(tester.takeException(), isNull);
    },
  );

  testWidgets('GameCard.preferredHeight fits both title and description', (
    tester,
  ) async {
    await tester.pumpWidget(
      narrowCard(
        title: 'Kariyer Kırılma Noktası',
        description:
            'Bir oyuncunun kariyer istatistiklerini olabildiğince '
            'yakın tahmin et.',
      ),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
    expect(find.textContaining('Kariyer'), findsOneWidget);
  });
}

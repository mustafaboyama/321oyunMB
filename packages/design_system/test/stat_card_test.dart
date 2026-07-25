import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  // Mirrors one cell of ProfileScreen's 3-column stat grid on an iPhone
  // SE-width viewport: crossAxisCount 3, mainAxisExtent StatCard.preferredHeight.
  Widget narrowStatCard({required String label, required String value}) {
    const cellWidth = 80.0;
    return MaterialApp(
      theme: AppTheme.light(),
      home: Scaffold(
        body: Align(
          alignment: Alignment.topLeft,
          child: SizedBox(
            width: cellWidth,
            height: StatCard.preferredHeight,
            child: StatCard(label: label, value: value),
          ),
        ),
      ),
    );
  }

  testWidgets('a long Turkish stat label does not overflow a narrow tile', (
    tester,
  ) async {
    await tester.pumpWidget(
      narrowStatCard(label: 'Galibiyet oranı', value: '58%'),
    );
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });

  testWidgets('a long Turkish loss label does not overflow a narrow tile', (
    tester,
  ) async {
    await tester.pumpWidget(narrowStatCard(label: 'Mağlubiyet', value: '12'));
    await tester.pumpAndSettle();

    expect(tester.takeException(), isNull);
  });
}

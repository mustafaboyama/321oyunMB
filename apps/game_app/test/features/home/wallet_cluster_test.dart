import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/features/home/presentation/widgets/wallet_cluster.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('is hidden entirely for a guest session', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, const Scaffold(body: WalletCluster())),
    );
    await tester.pumpAndSettle();

    expect(find.byType(WalletCluster), findsOneWidget);
    expect(find.byIcon(Icons.confirmation_number_rounded), findsNothing);
  });

  testWidgets(
    'shows the ticket total and current energy for an authenticated user',
    (tester) async {
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(
        wrapWithTestApp(container, const Scaffold(body: WalletCluster())),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.confirmation_number_rounded), findsOneWidget);
      expect(find.byIcon(Icons.bolt_rounded), findsOneWidget);
      // Fresh user: 3 free daily tickets, full 20/20 energy.
      expect(find.text('3'), findsOneWidget);
      expect(find.text('20'), findsOneWidget);
    },
  );
}

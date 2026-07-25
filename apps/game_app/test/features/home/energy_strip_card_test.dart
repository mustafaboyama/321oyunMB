import 'package:auth_domain/auth_domain.dart';
import 'package:energy_domain/energy_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/auth_providers.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/app/providers/energy_providers.dart';
import 'package:game_app/app/widget_keys.dart';
import 'package:game_app/features/home/presentation/widgets/energy_strip_card.dart';
import 'package:localization/localization.dart';

import '../../helpers/test_provider_scope.dart';

void main() {
  testWidgets('is hidden entirely for a guest session', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);

    await tester.pumpWidget(
      wrapWithTestApp(container, const Scaffold(body: EnergyStripCard())),
    );
    await tester.pumpAndSettle();

    expect(find.byKey(homeEnergyStripKey), findsNothing);
  });

  testWidgets(
    'a fresh authenticated user is shown as full, with no watch-ad button',
    (tester) async {
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(
        wrapWithTestApp(container, const Scaffold(body: EnergyStripCard())),
      );
      await tester.pumpAndSettle();

      expect(find.byKey(homeEnergyStripKey), findsOneWidget);
      expect(find.text('20/20'), findsOneWidget);
      expect(find.byIcon(Icons.smart_display_rounded), findsNothing);
    },
  );

  testWidgets(
    'after spending energy, the balance and a watch-ad option are shown',
    (tester) async {
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(
        wrapWithTestApp(container, const Scaffold(body: EnergyStripCard())),
      );
      await tester.pumpAndSettle();

      final userId =
          (container.read(authSessionProvider).value as AuthenticatedSession)
              .user
              .internalId
              .value;
      await container
          .read(energyRepositoryProvider)
          .spendEnergy(userId: userId, amount: 4, requestId: 'drain');
      container.invalidate(energyStateProvider);
      await tester.pumpAndSettle();

      expect(find.text('16/20'), findsOneWidget);
      expect(find.byIcon(Icons.smart_display_rounded), findsOneWidget);
    },
  );

  testWidgets('a Gold member never sees the watch-ad option', (tester) async {
    final container = await buildTestContainer(googleSignInConfigured: true);
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).signInWithGoogle();

    final goldState = EnergyState(
      userId: 'gold-user',
      currentEnergy: 4,
      maxEnergy: 20,
      lastEnergyUpdateAt: DateTime.now(),
      nextEnergyAt: DateTime.now().add(const Duration(minutes: 10)),
      membershipType: MembershipTier.gold,
      regenerationInterval: const Duration(minutes: 30),
    );

    final overriddenContainer = ProviderContainer(
      parent: container,
      overrides: [energyStateProvider.overrideWith((ref) async => goldState)],
    );
    addTearDown(overriddenContainer.dispose);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: overriddenContainer,
        child: MaterialApp(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          home: const Scaffold(body: EnergyStripCard()),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('4/20'), findsOneWidget);
    expect(find.byIcon(Icons.smart_display_rounded), findsNothing);
  });
}

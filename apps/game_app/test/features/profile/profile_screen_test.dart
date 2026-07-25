import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/app/providers/auth_providers.dart';
import 'package:game_app/app/providers/core_providers.dart';
import 'package:game_app/features/profile/presentation/screens/profile_screen.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:shared_models/shared_models.dart';
import 'package:tournament_domain/tournament_domain.dart';

import '../../helpers/test_provider_scope.dart';

Future<void> _registerUnverifiedUser(ProviderContainer container) async {
  await container
      .read(authRepositoryProvider)
      .registerWithEmail(
        email: 'unverified@example.com',
        password: 'correct-horse',
        profile: RegistrationProfile(
          email: 'unverified@example.com',
          password: 'correct-horse',
          passwordConfirmation: 'correct-horse',
          username: 'unverifieduser',
          displayName: 'Unverified User',
          countryCode: CountryCode('TR'),
          acceptedTermsOfService: true,
          acknowledgedPrivacyPolicy: true,
          marketingConsent: MarketingConsent.deny,
        ),
      );
}

void main() {
  GoRouter buildRouter() => GoRouter(
    initialLocation: '/profile',
    routes: [
      GoRoute(
        path: '/profile',
        builder: (context, state) => const ProfileScreen(),
      ),
      GoRoute(
        path: '/register',
        builder: (context, state) =>
            const Scaffold(body: Text('Register page')),
      ),
    ],
  );

  testWidgets('a guest sees a call to register instead of profile data', (
    tester,
  ) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).continueAsGuest();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: buildRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Create an account to continue'), findsOneWidget);
    expect(find.text('Register'), findsOneWidget);
  });

  testWidgets(
    'an authenticated user sees their username, player id, and mock stats',
    (tester) async {
      // Google sign-in is used here purely as a quick fixture to reach an
      // authenticated profile — it isn't testing Google sign-in itself —
      // so it needs `googleSignInConfigured: true` explicitly, since real
      // builds (and the default test container) treat it as unconfigured.
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: buildRouter(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.textContaining('@googleuser'), findsOneWidget);
      expect(find.textContaining('Player ID'), findsOneWidget);
      expect(find.text('Matches'), findsOneWidget);
    },
  );

  testWidgets('tapping the avatar opens the avatar picker sheet', (
    tester,
  ) async {
    final container = await buildTestContainer(googleSignInConfigured: true);
    addTearDown(container.dispose);
    await container.read(authRepositoryProvider).signInWithGoogle();

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: buildRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.byType(Avatar));
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    expect(find.text(l10n.profileChangeAvatarTitle), findsOneWidget);
    expect(find.text(l10n.profileAvatarTabUpload), findsOneWidget);
    expect(find.text(l10n.profileAvatarTabPresets), findsOneWidget);
  });

  testWidgets(
    'the stats section does not overflow on a narrow screen with Turkish '
    'labels like "Galibiyet %" and "Mağlubiyet"',
    (tester) async {
      // Google sign-in is used here purely as a quick fixture to reach an
      // authenticated profile — it isn't testing Google sign-in itself —
      // so it needs `googleSignInConfigured: true` explicitly, since real
      // builds (and the default test container) treat it as unconfigured.
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      // A `MediaQuery` wrapper only overrides ambient *reads*; it does not
      // resize the actual root view that constrains layout. Resizing
      // `tester.view` is what makes the stat grid really lay out at this
      // width — iPhone SE-sized, the narrowest common target and the
      // width at which the 3-column grid's cells are tightest.
      tester.view.physicalSize = const Size(320, 844);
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

      expect(tester.takeException(), isNull);
      expect(find.text('Galibiyet %'), findsOneWidget);
      expect(find.text('Mağlubiyet'), findsOneWidget);
    },
  );

  testWidgets('an unverified user sees the verification card with the reward '
      'amount pulled from config, not hardcoded', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    await _registerUnverifiedUser(container);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: buildRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Verify your email'), findsOneWidget);
    final configuredAmount = container
        .read(ticketEconomyConfigProvider)
        .emailVerificationRewardTickets;
    expect(
      find.text('Verify your email to earn +$configuredAmount bonus ticket'),
      findsOneWidget,
    );
  });

  testWidgets(
    'tapping resend shows a sent confirmation and disables further taps',
    (tester) async {
      final container = await buildTestContainer();
      addTearDown(container.dispose);
      await _registerUnverifiedUser(container);

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: buildRouter(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      await tester.tap(find.text('Resend email'));
      await tester.pumpAndSettle();

      expect(find.text('Verification email sent'), findsOneWidget);
      expect(find.text('Resend email'), findsNothing);
    },
  );

  testWidgets('dismissing the verification card hides it', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    await _registerUnverifiedUser(container);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: buildRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();
    expect(find.text('Verify your email'), findsOneWidget);

    await tester.tap(find.byTooltip('Dismiss'));
    await tester.pumpAndSettle();

    expect(find.text('Verify your email'), findsNothing);
  });

  testWidgets(
    'a verified user does not see the card, and the reward is granted '
    'exactly once — not on every rebuild',
    (tester) async {
      // Google sign-in's mock user is created with emailVerified: true —
      // used here as a fixture to reach the "already verified" state.
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: buildRouter(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.text('Verify your email'), findsNothing);

      final userId =
          (container.read(authSessionProvider).value as AuthenticatedSession)
              .user
              .internalId
              .value;
      final transactions = await container
          .read(tournamentRepositoryProvider)
          .getTicketTransactions(userId);
      expect(
        transactions
            .where(
              (t) => t.type == TicketTransactionType.emailVerificationReward,
            )
            .length,
        1,
      );

      // A rebuild (e.g. tapping into settings and back, or any state
      // change) must not grant the reward again.
      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: buildRouter(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final transactionsAfterRebuild = await container
          .read(tournamentRepositoryProvider)
          .getTicketTransactions(userId);
      expect(
        transactionsAfterRebuild
            .where(
              (t) => t.type == TicketTransactionType.emailVerificationReward,
            )
            .length,
        1,
      );
    },
  );

  testWidgets('tapping the Unverified badge opens the verification-method seam '
      "(email + a disabled, Coming-soon phone option), without touching "
      'the existing email-verification card at all', (tester) async {
    final container = await buildTestContainer();
    addTearDown(container.dispose);
    await _registerUnverifiedUser(container);

    await tester.pumpWidget(
      UncontrolledProviderScope(
        container: container,
        child: MaterialApp.router(
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          supportedLocales: AppLocalizations.supportedLocales,
          routerConfig: buildRouter(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    final l10n = await AppLocalizations.delegate.load(const Locale('en'));
    await tester.tap(find.text(l10n.verificationStatusUnverified));
    await tester.pumpAndSettle();

    expect(find.text(l10n.profileVerifyChooseMethodTitle), findsOneWidget);
    expect(find.text(l10n.profileVerifyEmailOption), findsOneWidget);
    expect(find.text(l10n.profileVerifyPhoneOption), findsOneWidget);
    final phoneTile = tester.widget<ListTile>(
      find.ancestor(
        of: find.text(l10n.profileVerifyPhoneOption),
        matching: find.byType(ListTile),
      ),
    );
    expect(phoneTile.enabled, isFalse);
  });

  testWidgets(
    'tapping an empty badge slot offers only earned badges, and picking '
    'one shows it in that slot',
    (tester) async {
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: buildRouter(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      // The mock repository deterministically earns exactly 3 of the 6
      // catalog badges (see `MockAchievementRepository`) — tap the first
      // empty slot (an "add" icon) to open the picker.
      await tester.tap(find.byIcon(Icons.add).first);
      await tester.pumpAndSettle();

      expect(find.text(l10n.profileBadgeChooseSheetTitle), findsOneWidget);
      expect(find.text(l10n.badgeOneYearPlayer), findsOneWidget); // earned
      expect(find.text(l10n.badgeFiveYearPlayer), findsNothing); // not earned

      await tester.tap(find.text(l10n.badgeOneYearPlayer));
      await tester.pumpAndSettle();

      // The slot itself renders an icon, not the badge's name as visible
      // text (see `_BadgeSlot`) — verify the pick actually persisted by
      // reading the repository state directly, the same way other tests
      // in this file verify ticket-ledger state.
      final userId =
          (container.read(authSessionProvider).value as AuthenticatedSession)
              .user
              .internalId
              .value;
      final showcase = await container
          .read(achievementRepositoryProvider)
          .getBadgeShowcase(userId);
      expect(showcase.first, 'player_1_year');
    },
  );

  testWidgets(
    'the footer shows a computed year and rights text, and the rate-us '
    'card is disabled/"Coming soon" since no store URL is configured yet',
    (tester) async {
      final container = await buildTestContainer(googleSignInConfigured: true);
      addTearDown(container.dispose);
      await container.read(authRepositoryProvider).signInWithGoogle();

      await tester.pumpWidget(
        UncontrolledProviderScope(
          container: container,
          child: MaterialApp.router(
            localizationsDelegates: AppLocalizations.localizationsDelegates,
            supportedLocales: AppLocalizations.supportedLocales,
            routerConfig: buildRouter(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      final l10n = await AppLocalizations.delegate.load(const Locale('en'));
      await tester.scrollUntilVisible(find.text(l10n.profileFooterRights), 300);
      expect(find.text(l10n.profileFooterRights), findsOneWidget);
      expect(find.textContaining('${DateTime.now().year}'), findsOneWidget);
      // "Coming soon" appears twice on this screen — the Match History
      // placeholder and the rate-us card — both legitimate.
      expect(find.text(l10n.commonComingSoon), findsNWidgets(2));
    },
  );
}

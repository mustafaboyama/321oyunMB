import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:leaderboard_domain/leaderboard_domain.dart';
import 'package:localization/localization.dart';
import 'package:notification_domain/notification_domain.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';
import '../../../auth/presentation/widgets/auth_gate.dart';
import '../../../games/catalogue/game_catalog.dart';
import '../widgets/home_section_type.dart';

final _leaderboardRepositoryProvider = Provider<LeaderboardRepository>(
  (ref) => MockLeaderboardRepository(),
);
final _notificationRepositoryProvider = Provider<NotificationRepository>(
  (ref) => MockNotificationRepository(),
);
const _verificationDismissalKey = 'game_app.verification_reminder_dismissed_at';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(analyticsServiceProvider).track(AnalyticsEvent.homeViewed());
    });
  }

  @override
  Widget build(BuildContext context) {
    final session = ref.watch(authSessionProvider).value;

    return Scaffold(
      body: SafeArea(
        child: ResponsivePageContainer(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              for (final section in defaultHomeSectionOrder) ...[
                _buildSection(context, ref, section, session),
                const SizedBox(height: AppSpacing.lg),
              ],
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildSection(
    BuildContext context,
    WidgetRef ref,
    HomeSectionType type,
    AuthSession? session,
  ) {
    final l10n = AppLocalizations.of(context);
    return switch (type) {
      HomeSectionType.welcomeHeader => _WelcomeHeader(session: session),
      HomeSectionType.verificationReminder => _VerificationReminder(
        session: session,
      ),
      HomeSectionType.guestCta =>
        session is GuestSession ? const _GuestCta() : const SizedBox.shrink(),
      HomeSectionType.announcements => const _AnnouncementsSection(),
      HomeSectionType.featuredGame => _FeaturedGameSection(
        title: l10n.homeFeaturedGame,
      ),
      HomeSectionType.continuePlaying => _PreviewSection(
        title: l10n.homeContinuePlaying,
      ),
      HomeSectionType.singlePlayerGames => _SinglePlayerGamesSection(
        title: l10n.homeSinglePlayerGames,
      ),
      HomeSectionType.onlineChallenges => _PreviewSection(
        title: l10n.homeOnlineChallenges,
      ),
      HomeSectionType.dailyChallenge => _PreviewSection(
        title: l10n.homeDailyChallenge,
      ),
      HomeSectionType.tournamentPreview => _PreviewSection(
        title: l10n.homeTournamentPreview,
      ),
      HomeSectionType.friendsActivity => _PreviewSection(
        title: l10n.homeFriendsActivity,
      ),
      HomeSectionType.leaderboardPreview => _LeaderboardPreviewSection(
        title: l10n.homeLeaderboardPreview,
      ),
    };
  }
}

class _WelcomeHeader extends StatelessWidget {
  const _WelcomeHeader({required this.session});

  final AuthSession? session;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final title = switch (session) {
      AuthenticatedSession(:final user) => l10n.homeWelcomeTitle(
        user.displayName,
      ),
      _ => l10n.homeWelcomeGuestTitle,
    };
    return Text(title, style: Theme.of(context).textTheme.headlineMedium);
  }
}

class _VerificationReminder extends ConsumerStatefulWidget {
  const _VerificationReminder({required this.session});

  final AuthSession? session;

  @override
  ConsumerState<_VerificationReminder> createState() =>
      _VerificationReminderState();
}

class _VerificationReminderState extends ConsumerState<_VerificationReminder> {
  static const _policy = EmailVerificationReminderPolicy();

  @override
  Widget build(BuildContext context) {
    final session = widget.session;
    if (session is! AuthenticatedSession || session.user.emailVerified) {
      return const SizedBox.shrink();
    }

    final l10n = AppLocalizations.of(context);
    final store = ref.watch(keyValueStoreProvider);

    return FutureBuilder<String?>(
      future: store.read(_verificationDismissalKey),
      builder: (context, snapshot) {
        if (!snapshot.hasData &&
            snapshot.connectionState != ConnectionState.done) {
          return const SizedBox.shrink();
        }
        final dismissedAt = snapshot.data != null
            ? DateTime.tryParse(snapshot.data!)
            : null;
        final shouldShow = _policy.shouldShow(
          isVerified: false,
          lastDismissedAt: dismissedAt,
          now: DateTime.now(),
        );
        if (!shouldShow) return const SizedBox.shrink();

        ref
            .read(analyticsServiceProvider)
            .track(AnalyticsEvent.emailVerificationReminderViewed());

        return AppCard(
          child: Row(
            children: [
              Icon(
                Icons.mark_email_unread_outlined,
                color: Theme.of(context).colorScheme.primary,
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.verificationReminderTitle,
                      style: Theme.of(context).textTheme.bodyLarge,
                    ),
                    Text(
                      l10n.verificationReminderBody,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                  ],
                ),
              ),
              TextActionButton(
                label: l10n.verificationReminderResend,
                onPressed: () =>
                    ref.read(authRepositoryProvider).resendVerificationEmail(),
              ),
              IconButton(
                icon: const Icon(Icons.close),
                tooltip: l10n.verificationReminderDismiss,
                onPressed: () async {
                  await store.write(
                    _verificationDismissalKey,
                    DateTime.now().toIso8601String(),
                  );
                  if (mounted) setState(() {});
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

class _GuestCta extends ConsumerWidget {
  const _GuestCta();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return AppCard(
      child: Row(
        children: [
          Expanded(
            child: Text(
              l10n.homeGuestCta,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          const SizedBox(width: AppSpacing.md),
          PrimaryButton(
            label: l10n.welcomeRegister,
            onPressed: () => context.push('/register'),
          ),
        ],
      ),
    );
  }
}

class _AnnouncementsSection extends ConsumerWidget {
  const _AnnouncementsSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final announcementsAsync = ref.watch(
      FutureProvider.autoDispose(
        (ref) => ref
            .watch(_notificationRepositoryProvider)
            .getActiveAnnouncements(DateTime.now()),
      ),
    );
    return announcementsAsync.when(
      loading: () => const SizedBox.shrink(),
      error: (error, stackTrace) => const SizedBox.shrink(),
      data: (announcements) {
        if (announcements.isEmpty) return const SizedBox.shrink();
        final announcement = announcements.first;
        return AppCard(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                announcement.title,
                style: Theme.of(context).textTheme.bodyLarge,
              ),
              Text(
                announcement.body,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
            ],
          ),
        );
      },
    );
  }
}

class _FeaturedGameSection extends StatelessWidget {
  const _FeaturedGameSection({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final featured = gameCatalog.first;
    return Consumer(
      builder: (context, ref, _) => Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: Theme.of(context).textTheme.titleMedium),
          const SizedBox(height: AppSpacing.sm),
          GameCard(
            title: gameCatalogTitle(l10n, featured.id),
            description: gameCatalogDescription(l10n, featured.id),
            icon: featured.icon,
            isPlayable: true,
            statusLabel: l10n.gameStatusPlayable,
            onTap: () async {
              final allowed = await AuthGate.ensureAuthenticated(
                context,
                ref,
                triggerAction: 'featured_game',
              );
              if (allowed && context.mounted) context.push(featured.route);
            },
          ),
        ],
      ),
    );
  }
}

class _SinglePlayerGamesSection extends StatelessWidget {
  const _SinglePlayerGamesSection({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final games = gameCatalog.where((g) => g.isPlayable).toList();
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        SizedBox(
          height: 160,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: games.length,
            separatorBuilder: (context, index) =>
                const SizedBox(width: AppSpacing.sm),
            itemBuilder: (context, index) {
              final game = games[index];
              return SizedBox(
                width: 220,
                child: Consumer(
                  builder: (context, ref, _) => GameCard(
                    title: gameCatalogTitle(l10n, game.id),
                    description: gameCatalogDescription(l10n, game.id),
                    icon: game.icon,
                    isPlayable: true,
                    statusLabel: l10n.gameStatusPlayable,
                    onTap: () async {
                      final allowed = await AuthGate.ensureAuthenticated(
                        context,
                        ref,
                        triggerAction: 'start_game:${game.id}',
                      );
                      if (allowed && context.mounted) context.push(game.route);
                    },
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _LeaderboardPreviewSection extends ConsumerWidget {
  const _LeaderboardPreviewSection({required this.title});

  final String title;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entriesAsync = ref.watch(
      FutureProvider.autoDispose(
        (ref) => ref
            .watch(_leaderboardRepositoryProvider)
            .getLeaderboard(
              const LeaderboardQuery(scope: LeaderboardScope.general),
            ),
      ),
    );
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(height: AppSpacing.sm),
        entriesAsync.when(
          loading: () => const LoadingStateView(),
          error: (error, stackTrace) => const SizedBox.shrink(),
          data: (entries) => Column(
            children: [
              for (final entry in entries.take(3))
                LeaderboardRow(
                  rank: entry.rank,
                  displayName: entry.displayName,
                  avatarSeed: entry.userId,
                  scoreLabel: '${entry.score}',
                ),
            ],
          ),
        ),
      ],
    );
  }
}

/// Shared card for sections that are not built yet (spec §16: online
/// challenges, daily challenge, tournaments, friends activity) — links to
/// a `ComingSoonPlaceholder` route rather than fabricating content.
class _PreviewSection extends StatelessWidget {
  const _PreviewSection({required this.title});

  final String title;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(title, style: Theme.of(context).textTheme.titleMedium),
            const SizedBox(width: AppSpacing.sm),
            AppBadge(label: l10n.commonPreview, tone: AppBadgeTone.info),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        AppCard(
          child: Text(
            l10n.commonComingSoon,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
        ),
      ],
    );
  }
}

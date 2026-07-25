import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:tournament_domain/tournament_domain.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/rating_providers.dart';
import '../../../../app/providers/ticket_providers.dart';
import '../../../../app/widget_keys.dart';

/// Real Tournament screen (replaces the `/tournament` `ComingSoonRoute`)
/// — tournaments themselves aren't playable yet (spec: "Turnuvalar
/// Yakında"), but the route/service/model infrastructure they'll need
/// (ticket balance, a separate Tournament Elo, `MatchMode.tournament` +
/// `TournamentEloStrategy` in `leaderboard_domain`) is already real and
/// wired — see `docs/matches-and-rating.md`. The "Turnuvaya Katıl" join
/// button is intentionally disabled, showing "Yakında" rather than being
/// hidden, so its eventual role stays visible.
class TournamentScreen extends ConsumerWidget {
  const TournamentScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider).value;

    if (session is! AuthenticatedSession) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.navTournament)),
        body: EmptyStateView(
          title: l10n.authGateTitle,
          message: l10n.authGateBody,
          actionLabel: l10n.authGateRegister,
          onAction: () => context.push('/register'),
        ),
      );
    }

    final ticketSummaryAsync = ref.watch(ticketSummaryProvider);
    final tournamentEloAsync = ref.watch(tournamentEloProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navTournament)),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              Center(
                child: Column(
                  children: [
                    const Icon(
                      Icons.emoji_events_outlined,
                      size: 48,
                      color: AppColors.primaryGreenDark,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppBadge(
                      label: l10n.commonComingSoon,
                      tone: AppBadgeTone.info,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    Text(
                      l10n.tournamentComingSoonTitle,
                      style: Theme.of(context).textTheme.headlineSmall,
                      textAlign: TextAlign.center,
                    ),
                    const SizedBox(height: AppSpacing.xs),
                    Text(
                      l10n.tournamentDescription,
                      style: Theme.of(context).textTheme.bodyMedium,
                      textAlign: TextAlign.center,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  Expanded(
                    child: ticketSummaryAsync.when(
                      loading: () => const LoadingStateView(),
                      error: (error, stackTrace) =>
                          ErrorStateView(message: l10n.errorUnknown),
                      data: (summary) => StatCard(
                        label: l10n.tournamentTicketsLabel,
                        value: summary is TicketSummary
                            ? '${summary.totalTickets}'
                            : '—',
                        icon: Icons.confirmation_number_rounded,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  Expanded(
                    child: tournamentEloAsync.when(
                      loading: () => const LoadingStateView(),
                      error: (error, stackTrace) =>
                          ErrorStateView(message: l10n.errorUnknown),
                      data: (elo) => StatCard(
                        label: l10n.tournamentEloLabel,
                        value: elo != null ? '$elo' : '—',
                        icon: Icons.emoji_events_outlined,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.lg),
              PrimaryButton(
                key: tournamentJoinButtonKey,
                label: l10n.commonComingSoon,
                onPressed: null,
              ),
              const SizedBox(height: AppSpacing.sm),
              SecondaryButton(
                label: l10n.homeInsufficientEnergyGoToMarket,
                onPressed: () => context.push('/market'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

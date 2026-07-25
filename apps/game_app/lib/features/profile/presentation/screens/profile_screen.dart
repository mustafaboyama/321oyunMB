import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:profile_domain/profile_domain.dart';
import 'package:shared_models/shared_models.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/profile_providers.dart';
import '../../../../app/providers/rating_providers.dart';
import '../widgets/avatar_picker_sheet.dart';
import '../widgets/badge_showcase.dart';
import '../widgets/email_verification_card.dart';
import '../widgets/profile_footer.dart';
import '../widgets/rate_app_card.dart';
import '../widgets/social_links_row.dart';
import '../widgets/verification_method_sheet.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key, this.trackViewAnalytics = true});

  /// `false` when this screen is rendered as a dimmed, non-interactive
  /// tutorial-step backdrop (see `tutorial_step_config.dart`) rather than
  /// a real visit — otherwise every tutorial step showing Profile would
  /// fire a misleading `profileViewed` event.
  final bool trackViewAnalytics;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider).value;

    if (trackViewAnalytics) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        ref
            .read(analyticsServiceProvider)
            .track(AnalyticsEvent.profileViewed(isOwnProfile: true));
      });
    }

    if (session is! AuthenticatedSession) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.profileTitle)),
        body: EmptyStateView(
          title: l10n.authGateTitle,
          message: l10n.authGateBody,
          actionLabel: l10n.authGateRegister,
          onAction: () => context.push('/register'),
        ),
      );
    }

    final profileAsync = ref.watch(profileProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.profileTitle),
        actions: [
          IconButton(
            icon: const Icon(Icons.settings_outlined),
            onPressed: () => context.push('/settings'),
          ),
        ],
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: profileAsync.when(
            loading: () => const LoadingStateView(),
            error: (error, stackTrace) =>
                ErrorStateView(message: l10n.errorUnknown),
            data: (profile) {
              if (profile == null) return const SizedBox.shrink();
              return ListView(
                padding: const EdgeInsets.all(AppSpacing.md),
                children: [
                  BadgeShowcase(
                    userId: profile.userId,
                    child: _ProfileHeader(
                      profile: profile,
                      emailVerified: session.user.emailVerified,
                      onChangeAvatar: () =>
                          _changeAvatar(context, profile.userId),
                      onEditDisplayName: () =>
                          _editDisplayName(context, ref, profile),
                      onTapVerificationBadge: session.user.emailVerified
                          ? null
                          : () => _chooseVerificationMethod(context),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.md),
                  EmailVerificationCard(
                    userId: session.user.internalId.value,
                    emailVerified: session.user.emailVerified,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  _ProfileStats(profile: profile),
                  const SizedBox(height: AppSpacing.lg),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.shield_outlined),
                    title: Text(l10n.profileFavoriteTeam),
                    subtitle: Text(
                      profile.favoriteTeamId ?? l10n.favoriteTeamNone,
                    ),
                    trailing: TextActionButton(
                      label: l10n.commonChange,
                      onPressed: () =>
                          context.push('/onboarding/favorite-team'),
                    ),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.public_outlined),
                    title: Text(l10n.profileCountry),
                    subtitle: Text(profile.countryCode.value),
                  ),
                  ListTile(
                    contentPadding: EdgeInsets.zero,
                    leading: const Icon(Icons.language_outlined),
                    title: Text(l10n.profileLanguage),
                    subtitle: Text(profile.preferredLocale.value),
                    trailing: TextActionButton(
                      label: l10n.commonChange,
                      onPressed: () => context.push('/settings'),
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ComingSoonPlaceholder(
                    title: l10n.profileMatchHistoryTitle,
                    previewLabel: l10n.commonPreview,
                    description: l10n.commonComingSoon,
                    icon: Icons.history_outlined,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  const SocialLinksRow(),
                  const SizedBox(height: AppSpacing.md),
                  const RateAppCard(),
                  const SizedBox(height: AppSpacing.lg),
                  const ProfileFooter(),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  Future<void> _changeAvatar(BuildContext context, InternalId userId) {
    return showAppBottomSheet<void>(
      context: context,
      builder: (context) => AvatarPickerSheet(userId: userId),
    );
  }

  Future<void> _chooseVerificationMethod(BuildContext context) {
    return showAppBottomSheet<void>(
      context: context,
      builder: (context) => const VerificationMethodSheet(),
    );
  }

  Future<void> _editDisplayName(
    BuildContext context,
    WidgetRef ref,
    Profile profile,
  ) async {
    final l10n = AppLocalizations.of(context);
    final controller = TextEditingController(text: profile.displayName);
    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l10n.profileEditDisplayName),
        content: AppTextField(
          label: l10n.registerDisplayNameLabel,
          controller: controller,
        ),
        actions: [
          TextActionButton(
            label: l10n.commonCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
          PrimaryButton(
            label: l10n.commonSave,
            onPressed: () => Navigator.of(context).pop(controller.text.trim()),
          ),
        ],
      ),
    );
    if (newName != null &&
        newName.isNotEmpty &&
        newName != profile.displayName) {
      await ref
          .read(profileRepositoryProvider)
          .updateDisplayName(userId: profile.userId, displayName: newName);
      ref.invalidate(profileProvider);
    }
  }
}

class _ProfileHeader extends StatelessWidget {
  const _ProfileHeader({
    required this.profile,
    required this.emailVerified,
    required this.onChangeAvatar,
    required this.onEditDisplayName,
    required this.onTapVerificationBadge,
  });

  final Profile profile;
  final bool emailVerified;
  final VoidCallback onChangeAvatar;
  final VoidCallback onEditDisplayName;
  final VoidCallback? onTapVerificationBadge;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Center(
      child: Column(
        children: [
          GestureDetector(
            onTap: onChangeAvatar,
            child: Stack(
              children: [
                Avatar(
                  displayName: profile.displayName,
                  seed: profile.userId.value,
                  avatarUrl: profile.avatarUrl,
                  size: 72,
                ),
                Positioned(
                  right: 0,
                  bottom: 0,
                  child: Container(
                    padding: const EdgeInsets.all(3),
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: AppColors.primaryGreenDark,
                    ),
                    child: const Icon(
                      Icons.edit_outlined,
                      size: 12,
                      color: Colors.white,
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.sm),
          GestureDetector(
            onTap: onEditDisplayName,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Flexible(
                  child: Text(
                    profile.displayName,
                    style: Theme.of(context).textTheme.headlineMedium,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ),
                const SizedBox(width: 4),
                const Icon(Icons.edit_outlined, size: 16),
              ],
            ),
          ),
          Text(
            '@${profile.username}',
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: 4),
          Text(
            '${l10n.profilePlayerId}: ${profile.playerId.value}',
            style: Theme.of(context).textTheme.labelSmall,
          ),
          const SizedBox(height: AppSpacing.xs),
          GestureDetector(
            onTap: onTapVerificationBadge,
            child: AppBadge(
              label: emailVerified
                  ? l10n.verificationStatusVerified
                  : l10n.verificationStatusUnverified,
              tone: emailVerified ? AppBadgeTone.success : AppBadgeTone.warning,
            ),
          ),
        ],
      ),
    );
  }
}

/// Row 1: Ranked Elo + Tournament Elo (from `leaderboard_domain`, kept
/// out of `Profile` itself — see `rating_providers.dart`). Row 2: a
/// left card (matches/wins/losses) and a right card (win%/loss%/total
/// points), both derived from `Profile`'s own existing fields — no
/// percentage divide-by-zero (`winRate`/`lossRate` already guard that).
class _ProfileStats extends ConsumerWidget {
  const _ProfileStats({required this.profile});

  final Profile profile;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final rankedEloAsync = ref.watch(rankedEloProvider);
    final tournamentEloAsync = ref.watch(tournamentEloProvider);

    String eloText(AsyncValue<int?> async) => async.when(
      loading: () => '…',
      error: (error, stackTrace) => '—',
      data: (value) => value == null ? '—' : '$value',
    );

    return Column(
      children: [
        Row(
          children: [
            Expanded(
              child: StatCard(
                label: l10n.profileStatsRankedElo,
                value: eloText(rankedEloAsync),
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: StatCard(
                label: l10n.profileStatsTournamentElo,
                value: eloText(tournamentEloAsync),
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpacing.sm),
        // `IntrinsicHeight` gives this Row a *finite* height derived from
        // its children's natural content height — required for
        // `CrossAxisAlignment.stretch` to match the two cards' heights;
        // without it, `.stretch` in this ListView's vertically-unbounded
        // context throws "BoxConstraints forces an infinite height."
        IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Expanded(
                child: _CompoundStatCard(
                  rows: [
                    (l10n.profileStatsMatches, '${profile.totalMatches}'),
                    (l10n.profileStatsWins, '${profile.wins}'),
                    (l10n.profileStatsLosses, '${profile.losses}'),
                  ],
                ),
              ),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: _CompoundStatCard(
                  rows: [
                    (
                      l10n.profileStatsWinPercent,
                      '${(profile.winRate * 100).round()}%',
                    ),
                    (
                      l10n.profileStatsLossPercent,
                      '${(profile.lossRate * 100).round()}%',
                    ),
                    (l10n.profileStatsTotalPoints, '${profile.totalPoints}'),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _CompoundStatCard extends StatelessWidget {
  const _CompoundStatCard({required this.rows});

  final List<(String, String)> rows;

  @override
  Widget build(BuildContext context) {
    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          for (final (label, value) in rows)
            Padding(
              padding: const EdgeInsets.symmetric(vertical: 3),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      label,
                      style: Theme.of(context).textTheme.bodySmall,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  const SizedBox(width: AppSpacing.xs),
                  Text(
                    value,
                    style: Theme.of(context).textTheme.bodyLarge?.copyWith(
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }
}

import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:profile_domain/profile_domain.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/profile_providers.dart';

class ProfileScreen extends ConsumerWidget {
  const ProfileScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider).value;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.profileViewed(isOwnProfile: true));
    });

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
                  Center(
                    child: Column(
                      children: [
                        Avatar(
                          displayName: profile.displayName,
                          seed: profile.userId.value,
                          size: 72,
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        GestureDetector(
                          onTap: () => _editDisplayName(context, ref, profile),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Text(
                                profile.displayName,
                                style: Theme.of(
                                  context,
                                ).textTheme.headlineMedium,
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
                        if (!session.user.emailVerified) ...[
                          const SizedBox(height: AppSpacing.xs),
                          AppBadge(
                            label: l10n.verificationStatusUnverified,
                            tone: AppBadgeTone.warning,
                          ),
                        ] else ...[
                          const SizedBox(height: AppSpacing.xs),
                          AppBadge(
                            label: l10n.verificationStatusVerified,
                            tone: AppBadgeTone.success,
                          ),
                        ],
                      ],
                    ),
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  GridView.count(
                    crossAxisCount: 3,
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    mainAxisSpacing: AppSpacing.sm,
                    crossAxisSpacing: AppSpacing.sm,
                    childAspectRatio: 1.3,
                    children: [
                      StatCard(
                        label: l10n.profileStatsMatches,
                        value: '${profile.totalMatches}',
                      ),
                      StatCard(
                        label: l10n.profileStatsWins,
                        value: '${profile.wins}',
                      ),
                      StatCard(
                        label: l10n.profileStatsLosses,
                        value: '${profile.losses}',
                      ),
                      StatCard(
                        label: l10n.profileStatsDraws,
                        value: '${profile.draws}',
                      ),
                      StatCard(
                        label: l10n.profileStatsWinRate,
                        value: '${(profile.winRate * 100).round()}%',
                      ),
                      StatCard(
                        label: l10n.profileStatsRating,
                        value: '${profile.generalRating}',
                      ),
                    ],
                  ),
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
                    title: l10n.profileBadgesTitle,
                    previewLabel: l10n.commonPreview,
                    description: l10n.commonComingSoon,
                    icon: Icons.military_tech_outlined,
                  ),
                  const SizedBox(height: AppSpacing.lg),
                  ComingSoonPlaceholder(
                    title: l10n.profileMatchHistoryTitle,
                    previewLabel: l10n.commonPreview,
                    description: l10n.commonComingSoon,
                    icon: Icons.history_outlined,
                  ),
                ],
              );
            },
          ),
        ),
      ),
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

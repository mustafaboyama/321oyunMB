import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/profile_providers.dart';
import '../../../../app/providers/rating_providers.dart';
import '../../../../app/widget_keys.dart';
import '../../../profile/profile_progression.dart';

/// The home header's right-side compact identity card — avatar, username,
/// level, and rank tier. Always present and entirely tappable to
/// `/profile` (spec: "Profil bilgi kutusunun tamamı tıklanabilir olsun"),
/// regardless of auth state: a guest sees a lightweight placeholder that
/// still routes to Profile (which itself already shows the register
/// prompt) rather than the header having to special-case hiding itself.
class ProfileHeaderCard extends ConsumerWidget {
  const ProfileHeaderCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider).value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: homeProfileHeaderCardKey,
        borderRadius: BorderRadius.circular(16),
        onTap: () => context.push('/profile'),
        child: Container(
          constraints: const BoxConstraints(maxWidth: 190, minHeight: 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          alignment: Alignment.centerLeft,
          child: session is AuthenticatedSession
              ? _AuthenticatedCard(l10n: l10n)
              : _PlaceholderContent(label: l10n.homeGuestLabel),
        ),
      ),
    );
  }
}

class _AuthenticatedCard extends ConsumerWidget {
  const _AuthenticatedCard({required this.l10n});

  final AppLocalizations l10n;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final profileAsync = ref.watch(profileProvider);
    // Ranked Elo (not `profile.generalRating`, which nothing ever
    // updates after profile creation) — see `profile_progression.dart`'s
    // doc comment. Falls back to the 1000 baseline for the brief window
    // before this resolves; both providers are fast in-memory mocks, so
    // this is not user-visible in practice.
    final rankedElo = ref.watch(rankedEloProvider).value ?? 1000;
    return profileAsync.when(
      loading: () => const _SkeletonContent(),
      error: (error, stackTrace) =>
          _PlaceholderContent(label: l10n.homeGuestLabel),
      data: (profile) {
        if (profile == null) {
          return _PlaceholderContent(label: l10n.homeGuestLabel);
        }
        final level = levelForRating(rankedElo);
        final rank = rankTierForRating(l10n, rankedElo);
        return Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Avatar(
              displayName: profile.displayName,
              seed: profile.userId.value,
              size: 32,
            ),
            const SizedBox(width: AppSpacing.xs),
            Flexible(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    '@${profile.username}',
                    style: Theme.of(context).textTheme.labelSmall?.copyWith(
                      fontWeight: FontWeight.w700,
                      color: AppColors.textPrimary,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  Text(
                    '${l10n.profileLevelLabel(level)} · $rank',
                    style: Theme.of(
                      context,
                    ).textTheme.labelSmall?.copyWith(fontSize: 10),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ],
        );
      },
    );
  }
}

class _PlaceholderContent extends StatelessWidget {
  const _PlaceholderContent({required this.label});

  final String label;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircleAvatar(
          radius: 16,
          backgroundColor: AppColors.surfaceMint,
          child: Icon(
            Icons.person_outline,
            size: 18,
            color: AppColors.primaryGreenDark,
          ),
        ),
        const SizedBox(width: AppSpacing.xs),
        Flexible(
          child: Text(
            label,
            style: Theme.of(context).textTheme.labelSmall,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }
}

/// Shown while [profileProvider] is still resolving — a safe placeholder
/// rather than blank space or a spinner that shifts layout once data
/// arrives (spec: "Veri yoksa güvenli placeholder/skeleton kullan").
class _SkeletonContent extends StatelessWidget {
  const _SkeletonContent();

  @override
  Widget build(BuildContext context) {
    Widget bar(double width, double height) => Container(
      width: width,
      height: height,
      decoration: BoxDecoration(
        color: AppColors.border,
        borderRadius: BorderRadius.circular(4),
      ),
    );

    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        const CircleAvatar(radius: 16, backgroundColor: AppColors.border),
        const SizedBox(width: AppSpacing.xs),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [bar(64, 10), const SizedBox(height: 4), bar(84, 8)],
        ),
      ],
    );
  }
}

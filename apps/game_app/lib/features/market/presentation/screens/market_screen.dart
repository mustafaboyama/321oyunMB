import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:energy_domain/energy_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';
import 'package:store_domain/store_domain.dart';
import 'package:tournament_domain/tournament_domain.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/energy_providers.dart';
import '../../../../app/providers/store_providers.dart';
import '../../../../app/providers/ticket_providers.dart';
import '../../../../app/widget_keys.dart';
import '../../../../shared/platform_info.dart';

/// Real Market screen (replaces the `/market` `ComingSoonRoute`) — a
/// functional ticket section (spec: the wallet chip's ticket indicator
/// must route here), an energy cross-link, and a clearly-labeled
/// "coming soon" panel for real-money ticket purchases, since no payment
/// provider is connected yet (`docs/roadmap.md`'s existing
/// "Requires an external provider decision" list — do not fabricate a
/// fake purchase flow here).
class MarketScreen extends ConsumerWidget {
  const MarketScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider).value;

    if (session is! AuthenticatedSession) {
      return Scaffold(
        appBar: AppBar(title: Text(l10n.navMarket)),
        body: EmptyStateView(
          title: l10n.authGateTitle,
          message: l10n.authGateBody,
          actionLabel: l10n.authGateRegister,
          onAction: () => context.push('/register'),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: Text(l10n.navMarket)),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              _TicketSection(key: marketTicketSectionKey),
              const SizedBox(height: AppSpacing.lg),
              const _EnergySection(),
              const SizedBox(height: AppSpacing.lg),
              const _GoldSection(),
            ],
          ),
        ),
      ),
    );
  }
}

class _TicketSection extends ConsumerWidget {
  const _TicketSection({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final summaryAsync = ref.watch(ticketSummaryProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.marketTicketsSectionTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        summaryAsync.when(
          loading: () => const LoadingStateView(),
          error: (error, stackTrace) =>
              ErrorStateView(message: l10n.errorUnknown),
          data: (summary) {
            if (summary is! TicketSummary) return const SizedBox.shrink();
            return Row(
              children: [
                Expanded(
                  child: StatCard(
                    label: l10n.marketFreeTickets,
                    value: '${summary.dailyFreeTickets}',
                    icon: Icons.confirmation_number_rounded,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: StatCard(
                    label: l10n.marketPersistentTickets,
                    value: '${summary.persistentTickets}',
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: StatCard(
                    label: l10n.marketTotalTickets,
                    value: '${summary.totalTickets}',
                  ),
                ),
              ],
            );
          },
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.marketEarnMoreTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.xs),
        _EarnMoreRow(
          icon: Icons.wb_sunny_outlined,
          text: l10n.marketDailyFreeTicketsBody,
        ),
        _EarnMoreRow(
          icon: Icons.mark_email_unread_outlined,
          text: l10n.marketEmailVerificationBody,
          onTap: () => context.push('/profile'),
        ),
        const SizedBox(height: AppSpacing.md),
        Text(
          l10n.marketPurchaseSectionTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        // Real-money purchase stays feature-flagged off until tournaments
        // launch (see `tournamentPurchasesEnabled`'s doc comment) — every
        // tile below renders in the same disabled/"coming soon" state
        // regardless of dev/prod while the flag is false.
        for (final product
            in ref
                .watch(productCatalogConfigProvider)
                .productsOfKind(ProductKind.ticket))
          _ProductTile(
            product: product,
            enabled: tournamentPurchasesEnabled,
            label: l10n.marketTicketPackLabel(product.amount),
          ),
      ],
    );
  }
}

class _EarnMoreRow extends StatelessWidget {
  const _EarnMoreRow({required this.icon, required this.text, this.onTap});

  final IconData icon;
  final String text;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(AppRadius.sm),
      child: Padding(
        padding: const EdgeInsets.symmetric(vertical: 6),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(icon, size: 18, color: AppColors.primaryGreenDark),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Text(text, style: Theme.of(context).textTheme.bodySmall),
            ),
          ],
        ),
      ),
    );
  }
}

class _EnergySection extends ConsumerWidget {
  const _EnergySection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final energyAsync = ref.watch(energyStateProvider);
    final rewardAmount = ref.watch(
      energyEconomyConfigProvider.select((c) => c.rewardedAdEnergyAmount),
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.marketEnergySectionTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        energyAsync.when(
          loading: () => const LoadingStateView(),
          error: (error, stackTrace) =>
              ErrorStateView(message: l10n.errorUnknown),
          data: (state) {
            if (state is! EnergyState) return const SizedBox.shrink();
            final isFull = state.currentEnergy >= state.maxEnergy;
            final isGold = state.membershipType == MembershipTier.gold;
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.bolt_rounded,
                        color: AppColors.warning,
                        size: 28,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          '${state.currentEnergy}/${state.maxEnergy}',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                      ),
                    ],
                  ),
                  // A full-width button below the count rather than
                  // inline beside it — the "watch ad" label is long
                  // enough in some locales to overflow a Row on a narrow
                  // phone if it's squeezed next to the icon+count.
                  if (!isFull && !isGold) ...[
                    const SizedBox(height: AppSpacing.sm),
                    SizedBox(
                      width: double.infinity,
                      child: SecondaryButton(
                        label: l10n.homeInsufficientEnergyWatchAd(rewardAmount),
                        onPressed: () => watchRewardedAdForEnergy(ref),
                      ),
                    ),
                  ],
                ],
              ),
            );
          },
        ),
        for (final product
            in ref
                .watch(productCatalogConfigProvider)
                .productsOfKind(ProductKind.energy))
          _ProductTile(
            product: product,
            enabled: true,
            label: l10n.marketEnergyPackLabel(product.amount),
          ),
      ],
    );
  }
}

/// One purchasable pack — shared by the Energy/Ticket sections (and,
/// styled slightly differently inline, Gold). Deliberately a compact
/// icon+label+price+button card, not a data-table/checkbox row, so the
/// Market keeps the app's existing light-mint/off-white/black/green game
/// styling rather than reading like corporate e-commerce.
class _ProductTile extends ConsumerWidget {
  const _ProductTile({
    required this.product,
    required this.enabled,
    required this.label,
  });

  final StoreProduct product;
  final bool enabled;
  final String label;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.only(top: AppSpacing.xs),
      child: AppCard(
        child: Row(
          children: [
            Icon(
              product.kind == ProductKind.ticket
                  ? Icons.confirmation_number_rounded
                  : Icons.bolt_rounded,
              color: AppColors.primaryGreenDark,
            ),
            const SizedBox(width: AppSpacing.sm),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(label, style: Theme.of(context).textTheme.bodyLarge),
                  Text(
                    product.displayPrice,
                    style: Theme.of(context).textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            const SizedBox(width: AppSpacing.sm),
            if (enabled)
              SecondaryButton(
                label: l10n.marketBuyButton,
                onPressed: () => _buyProduct(context, ref, product),
              )
            else
              AppBadge(label: l10n.commonComingSoon, tone: AppBadgeTone.info),
          ],
        ),
      ),
    );
  }
}

/// Buys [product] via [purchaseRepositoryProvider] and, only on success,
/// refreshes the relevant balance providers — the client never computes
/// or trusts a resulting balance itself, it just re-reads it.
Future<void> _buyProduct(
  BuildContext context,
  WidgetRef ref,
  StoreProduct product,
) async {
  final l10n = AppLocalizations.of(context);
  final session = ref.read(authSessionProvider).value;
  if (session is! AuthenticatedSession) return;
  final userId = session.user.internalId.value;

  final outcome = await ref
      .read(purchaseRepositoryProvider)
      .purchaseProduct(
        userId: userId,
        productId: product.productId,
        platform: currentPurchasePlatform(),
      );

  if (!context.mounted) return;
  if (outcome.isSuccess) {
    ref.invalidate(ticketSummaryProvider);
    ref.invalidate(energyStateProvider);
    ref.invalidate(goldMembershipStatusProvider);
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(l10n.marketPurchaseSuccessMessage)));
  } else {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(l10n.marketPurchaseNotAvailableMessage)),
    );
  }
}

class _GoldSection extends ConsumerWidget {
  const _GoldSection();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final statusAsync = ref.watch(goldMembershipStatusProvider);
    final goldProduct = ref
        .watch(productCatalogConfigProvider)
        .productsOfKind(ProductKind.goldMembership)
        .first;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.marketGoldSectionTitle,
          style: Theme.of(context).textTheme.titleMedium,
        ),
        const SizedBox(height: AppSpacing.sm),
        statusAsync.when(
          loading: () => const LoadingStateView(),
          error: (error, stackTrace) =>
              ErrorStateView(message: l10n.errorUnknown),
          data: (status) {
            final isActive = status?.isActive ?? false;
            return AppCard(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const Icon(
                        Icons.workspace_premium_rounded,
                        color: AppColors.warning,
                      ),
                      const SizedBox(width: AppSpacing.sm),
                      Expanded(
                        child: Text(
                          isActive
                              ? l10n.marketGoldActiveLabel(
                                  _formatDate(status!.expiresAt!),
                                )
                              : l10n.marketGoldInactiveLabel,
                          style: Theme.of(context).textTheme.bodyLarge,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.sm),
                  _GoldBenefitRow(text: l10n.marketGoldBenefitEnergyCap),
                  _GoldBenefitRow(text: l10n.marketGoldBenefitNoAds),
                  _GoldBenefitRow(text: l10n.marketGoldBenefitBadge),
                  _GoldBenefitRow(text: l10n.marketGoldBenefitMore),
                  if (!isActive) ...[
                    const SizedBox(height: AppSpacing.sm),
                    Row(
                      children: [
                        Expanded(
                          child: Text(
                            goldProduct.displayPrice,
                            style: Theme.of(context).textTheme.titleMedium,
                          ),
                        ),
                        PrimaryButton(
                          label: l10n.marketGoldSubscribeButton,
                          onPressed: () =>
                              _buyProduct(context, ref, goldProduct),
                        ),
                      ],
                    ),
                  ],
                ],
              ),
            );
          },
        ),
      ],
    );
  }
}

class _GoldBenefitRow extends StatelessWidget {
  const _GoldBenefitRow({required this.text});

  final String text;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 2),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Icon(
            Icons.check_circle_rounded,
            size: 16,
            color: AppColors.primaryGreenDark,
          ),
          const SizedBox(width: AppSpacing.xs),
          Expanded(
            child: Text(text, style: Theme.of(context).textTheme.bodySmall),
          ),
        ],
      ),
    );
  }
}

String _formatDate(DateTime date) =>
    '${date.day.toString().padLeft(2, '0')}.'
    '${date.month.toString().padLeft(2, '0')}.'
    '${date.year}';

/// Real-money ticket purchases must stay off in production until
/// tournaments (the only thing tickets are spent on beyond the free
/// daily grant) actually launch and a payment provider is connected —
/// spec: "Turnuva henüz aktif olmadığı için gerçek ödeme özelliğini
/// production ortamında feature flag ile yönet." No purchase flow exists
/// at all yet (see `docs/unresolved-decisions.md`'s "Payment provider"
/// entry), so this constant has nothing to gate today — it exists so the
/// eventual real purchase button has an explicit, already-agreed-upon
/// place to check before it's wired up, rather than shipping enabled by
/// default.
const bool tournamentPurchasesEnabled = false;

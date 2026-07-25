import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/energy_providers.dart';
import '../../../../app/providers/ticket_providers.dart';
import '../../../../app/widget_keys.dart';

/// Compact "light game-card"-styled indicator immediately left of the
/// profile box, showing the user's ticket and energy totals — tapping
/// either opens Market (spec: ticket indicator routes to Market's ticket
/// section). Hidden entirely for a guest session: unlike the profile
/// card, there is no meaningful placeholder to show for a resource a
/// guest cannot yet have.
class WalletCluster extends ConsumerWidget {
  const WalletCluster({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(authSessionProvider).value;
    if (session is! AuthenticatedSession) return const SizedBox.shrink();

    final ticketSummary = ref.watch(ticketSummaryProvider).value;
    final energyState = ref.watch(energyStateProvider).value;

    return Material(
      color: Colors.transparent,
      child: InkWell(
        key: homeWalletClusterKey,
        borderRadius: BorderRadius.circular(AppRadius.lg),
        onTap: () => context.push('/market'),
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpacing.sm,
            vertical: 6,
          ),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(AppRadius.lg),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              _WalletValue(
                icon: Icons.confirmation_number_rounded,
                iconColor: AppColors.primaryGreenDark,
                value: ticketSummary?.totalTickets,
              ),
              const SizedBox(width: AppSpacing.xs),
              Container(width: 1, height: 18, color: AppColors.border),
              const SizedBox(width: AppSpacing.xs),
              _WalletValue(
                icon: Icons.bolt_rounded,
                iconColor: AppColors.warning,
                value: energyState?.currentEnergy,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _WalletValue extends StatelessWidget {
  const _WalletValue({
    required this.icon,
    required this.iconColor,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;

  /// `null` while still loading — shown as a thin skeleton bar instead of
  /// a flash of "0" that would misrepresent the balance for a moment.
  final int? value;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 15, color: iconColor),
        const SizedBox(width: 3),
        value == null
            ? Container(
                width: 14,
                height: 10,
                decoration: BoxDecoration(
                  color: AppColors.border,
                  borderRadius: BorderRadius.circular(3),
                ),
              )
            : Text(
                '$value',
                style: Theme.of(context).textTheme.labelSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
      ],
    );
  }
}

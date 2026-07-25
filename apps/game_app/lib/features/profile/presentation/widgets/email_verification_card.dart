import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/core_providers.dart';

const _verificationDismissalKey = 'game_app.verification_reminder_dismissed_at';

/// A small, dismissible nudge card for an unverified email, with the
/// one-time ticket reward for verifying — lives in Profile (moved off
/// Home, which had a real layout-overflow bug in its old banner; see
/// `home_section_type.dart`'s doc comment for why).
///
/// State model (spec §6's `unverified` / `verification_pending` /
/// `verified` / `reward_claimed`): `unverified` and `verified` map
/// directly to [emailVerified]; `verification_pending` is the brief
/// "email sent" confirmation right after tapping resend — kept as
/// ephemeral in-widget state rather than a persisted flag, since without
/// a real mail service there is nothing durable to actually track (a
/// fabricated persisted "pending" status would imply more backend
/// sophistication than exists — spec: "sahte şekilde e-postayı
/// doğrulanmış gösterme"); `reward_claimed` is derived, not stored here
/// at all — seeing [emailVerified] flip to `true` is what triggers
/// [TournamentRepository.grantEmailVerificationReward], which is
/// idempotent on its own (see that method's doc comment), so this widget
/// never needs to know whether the reward was *already* claimed before
/// this build.
///
/// Hidden entirely once verified (spec: "kartı tamamen gizle") — Profile
/// keeps its own small Verified/Unverified badge next to the avatar
/// either way, so status stays reachable without this card.
class EmailVerificationCard extends ConsumerStatefulWidget {
  const EmailVerificationCard({
    required this.userId,
    required this.emailVerified,
    super.key,
  });

  final String userId;
  final bool emailVerified;

  @override
  ConsumerState<EmailVerificationCard> createState() =>
      _EmailVerificationCardState();
}

class _EmailVerificationCardState extends ConsumerState<EmailVerificationCard> {
  static const _policy = EmailVerificationReminderPolicy();

  bool _isSendingResend = false;
  bool _justSentResend = false;

  @override
  void initState() {
    super.initState();
    if (widget.emailVerified) _grantRewardIfNeeded();
  }

  @override
  void didUpdateWidget(covariant EmailVerificationCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.emailVerified && !oldWidget.emailVerified) {
      _grantRewardIfNeeded();
    }
  }

  /// Idempotent on the repository side (see
  /// `TournamentRepository.grantEmailVerificationReward`'s doc comment) —
  /// calling this on every "became verified" transition (app reopened
  /// after clicking the link, or this widget simply rebuilding) is safe
  /// by design, never double-grants, and is how a real deep-link handler
  /// would eventually plug in here too (spec: "uygulama yeniden
  /// açıldığında ... doğrulama durumu backend'den yenilenebilsin").
  Future<void> _grantRewardIfNeeded() async {
    final granted = await ref
        .read(tournamentRepositoryProvider)
        .grantEmailVerificationReward(widget.userId);
    if (granted && mounted) {
      final amount = ref
          .read(ticketEconomyConfigProvider)
          .emailVerificationRewardTickets;
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.emailVerificationRewardGranted(amount: amount));
    }
  }

  Future<void> _resend() async {
    setState(() => _isSendingResend = true);
    try {
      await ref.read(authRepositoryProvider).resendVerificationEmail();
      if (mounted) setState(() => _justSentResend = true);
    } finally {
      if (mounted) setState(() => _isSendingResend = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    if (widget.emailVerified) return const SizedBox.shrink();

    final l10n = AppLocalizations.of(context);
    final store = ref.watch(keyValueStoreProvider);
    final rewardAmount = ref.watch(
      ticketEconomyConfigProvider.select(
        (c) => c.emailVerificationRewardTickets,
      ),
    );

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

        return Container(
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceMint,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Icon(
                    Icons.mark_email_unread_outlined,
                    color: AppColors.primaryGreenDark,
                    size: 20,
                  ),
                  const SizedBox(width: AppSpacing.sm),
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
                          style: Theme.of(context).textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  SizedBox(
                    width: 32,
                    height: 32,
                    child: IconButton(
                      padding: EdgeInsets.zero,
                      icon: const Icon(Icons.close, size: 16),
                      tooltip: l10n.verificationReminderDismiss,
                      onPressed: () async {
                        await store.write(
                          _verificationDismissalKey,
                          DateTime.now().toIso8601String(),
                        );
                        if (mounted) setState(() {});
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: AppSpacing.sm),
              Row(
                children: [
                  const Icon(
                    Icons.confirmation_number_outlined,
                    size: 15,
                    color: AppColors.primaryGreenDark,
                  ),
                  const SizedBox(width: 4),
                  Expanded(
                    child: Text(
                      l10n.emailVerificationRewardBody(rewardAmount),
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: AppColors.primaryGreenDark,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const SizedBox(width: AppSpacing.sm),
                  TextActionButton(
                    label: _justSentResend
                        ? l10n.verificationReminderSent
                        : l10n.verificationReminderResend,
                    onPressed: (_justSentResend || _isSendingResend)
                        ? null
                        : _resend,
                  ),
                ],
              ),
            ],
          ),
        );
      },
    );
  }
}

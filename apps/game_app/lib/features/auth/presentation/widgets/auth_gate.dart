import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';

enum _AuthGateChoice { register, signIn }

/// The single reusable gate for every guest-restricted action (spec §7):
/// starting a game, joining/creating an online room, adding a friend,
/// joining a clan, ranked play, tournament entry, ticket purchase,
/// reporting, and account-only profile features. No screen implements its
/// own "you must sign in" dialog — they all call
/// [AuthGate.ensureAuthenticated].
final class AuthGate {
  const AuthGate._();

  /// Returns `true` if the caller may proceed immediately (already
  /// authenticated). Otherwise shows the gate, and returns `false` — the
  /// caller must not perform the restricted action; if the user chose
  /// Register/Sign in, they are navigated there instead.
  static Future<bool> ensureAuthenticated(
    BuildContext context,
    WidgetRef ref, {
    required String triggerAction,
  }) async {
    final session = ref.read(authSessionProvider).value;
    if (session is AuthenticatedSession) return true;

    ref
        .read(analyticsServiceProvider)
        .track(AnalyticsEvent.authGateViewed(triggerAction: triggerAction));

    final choice = await showAppBottomSheet<_AuthGateChoice>(
      context: context,
      builder: (context) => const _AuthGateSheet(),
    );

    if (!context.mounted) return false;
    switch (choice) {
      case _AuthGateChoice.register:
        context.push('/register');
      case _AuthGateChoice.signIn:
        context.push('/sign-in');
      case null:
        break;
    }
    return false;
  }
}

class _AuthGateSheet extends StatelessWidget {
  const _AuthGateSheet();

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Padding(
      padding: const EdgeInsets.all(AppSpacing.lg),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text(
            l10n.authGateTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.sm),
          Text(
            l10n.authGateBody,
            style: Theme.of(context).textTheme.bodyMedium,
          ),
          const SizedBox(height: AppSpacing.lg),
          PrimaryButton(
            label: l10n.authGateRegister,
            onPressed: () =>
                Navigator.of(context).pop(_AuthGateChoice.register),
          ),
          const SizedBox(height: AppSpacing.sm),
          SecondaryButton(
            label: l10n.authGateSignIn,
            onPressed: () => Navigator.of(context).pop(_AuthGateChoice.signIn),
          ),
          const SizedBox(height: AppSpacing.sm),
          TextActionButton(
            label: l10n.authGateCancel,
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

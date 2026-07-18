import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/core_providers.dart';

class WelcomeScreen extends ConsumerWidget {
  const WelcomeScreen({
    required this.onContinueAsGuest,
    required this.onSignIn,
    required this.onRegister,
    super.key,
  });

  final VoidCallback onContinueAsGuest;
  final VoidCallback onSignIn;
  final VoidCallback onRegister;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      body: SafeArea(
        child: ResponsivePageContainer(
          maxWidth: 480,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Spacer(flex: 2),
                Icon(
                  Icons.sports_soccer,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: AppSpacing.lg),
                Text(
                  l10n.welcomeTitle,
                  style: Theme.of(context).textTheme.headlineMedium,
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  l10n.welcomeSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                  textAlign: TextAlign.center,
                ),
                const Spacer(flex: 3),
                PrimaryButton(
                  label: l10n.welcomeRegister,
                  onPressed: onRegister,
                ),
                const SizedBox(height: AppSpacing.sm),
                SecondaryButton(label: l10n.welcomeSignIn, onPressed: onSignIn),
                const SizedBox(height: AppSpacing.sm),
                TextActionButton(
                  label: l10n.welcomeContinueAsGuest,
                  onPressed: () {
                    ref
                        .read(analyticsServiceProvider)
                        .track(AnalyticsEvent.guestModeStarted());
                    onContinueAsGuest();
                  },
                ),
                const SizedBox(height: AppSpacing.lg),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

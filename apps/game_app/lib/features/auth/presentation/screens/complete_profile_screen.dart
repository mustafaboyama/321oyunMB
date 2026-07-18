import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';

/// Shown once, right after a social sign-in whose account is missing
/// required profile fields (spec §10). The mock auth session's
/// `requiresProfileCompletion` flag has no clean reset path without
/// re-triggering sign-in, so completion is tracked in
/// `onboarding_domain` instead — see that package's doc comment on
/// `hasCompletedProfileAfterSocialSignIn`.
class CompleteProfileScreen extends ConsumerStatefulWidget {
  const CompleteProfileScreen({required this.onCompleted, super.key});

  final VoidCallback onCompleted;

  @override
  ConsumerState<CompleteProfileScreen> createState() =>
      _CompleteProfileScreenState();
}

class _CompleteProfileScreenState extends ConsumerState<CompleteProfileScreen> {
  late final TextEditingController _displayNameController;
  bool _isSubmitting = false;

  @override
  void initState() {
    super.initState();
    final session = ref.read(authSessionProvider).value;
    final user = session is AuthenticatedSession ? session.user : null;
    _displayNameController = TextEditingController(
      text: user?.displayName ?? '',
    );
  }

  @override
  void dispose() {
    _displayNameController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider).value;
    final user = session is AuthenticatedSession ? session.user : null;

    return Scaffold(
      appBar: AppBar(title: Text(l10n.registerCompleteProfileTitle)),
      body: SafeArea(
        child: ResponsivePageContainer(
          maxWidth: 420,
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.registerCompleteProfileBody,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.lg),
                AppTextField(
                  label: l10n.registerDisplayNameLabel,
                  controller: _displayNameController,
                ),
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: l10n.commonContinue,
                  isLoading: _isSubmitting,
                  onPressed: user == null
                      ? null
                      : () async {
                          setState(() => _isSubmitting = true);
                          await ref
                              .read(profileRepositoryProvider)
                              .ensureProfile(
                                userId: user.internalId,
                                playerId: user.playerId,
                                username: user.username,
                                displayName:
                                    _displayNameController.text.trim().isEmpty
                                    ? user.displayName
                                    : _displayNameController.text.trim(),
                                countryCode: user.countryCode,
                                preferredLocale: user.preferredLocale,
                                createdAt: user.createdAt,
                              );
                          await ref
                              .read(onboardingRepositoryProvider)
                              .markProfileCompletedAfterSocialSignIn();
                          if (mounted) widget.onCompleted();
                        },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

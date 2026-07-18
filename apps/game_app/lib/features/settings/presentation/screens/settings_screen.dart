import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/locale_providers.dart';
import '../../../../app/providers/onboarding_providers.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider).value;
    final localeAsync = ref.watch(localeControllerProvider);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.settingsTitle)),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: ListView(
            padding: const EdgeInsets.all(AppSpacing.md),
            children: [
              ListTile(
                leading: const Icon(Icons.language_outlined),
                title: Text(l10n.settingsLanguage),
                subtitle: Text(localeAsync.value?.value ?? ''),
                onTap: () => _openLanguagePicker(context, ref),
              ),
              ListTile(
                leading: const Icon(Icons.school_outlined),
                title: Text(l10n.settingsReplayTutorial),
                onTap: () async {
                  ref
                      .read(analyticsServiceProvider)
                      .track(AnalyticsEvent.tutorialStarted());
                  await ref.read(tutorialControllerProvider.notifier).replay();
                  if (context.mounted) context.push('/tutorial');
                },
              ),
              const Divider(),
              if (session is AuthenticatedSession) ...[
                ListTile(
                  leading: const Icon(Icons.verified_user_outlined),
                  title: Text(l10n.settingsAccount),
                  subtitle: Text(
                    session.user.emailVerified
                        ? l10n.verificationStatusVerified
                        : l10n.verificationStatusUnverified,
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.logout_outlined),
                  title: Text(l10n.settingsSignOut),
                  onTap: () => ref.read(authRepositoryProvider).signOut(),
                ),
                const Divider(),
              ],
              ListTile(
                leading: const Icon(Icons.privacy_tip_outlined),
                title: Text(l10n.settingsPrivacyPolicy),
                onTap: () {},
              ),
              ListTile(
                leading: const Icon(Icons.description_outlined),
                title: Text(l10n.settingsTermsOfService),
                onTap: () {},
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _openLanguagePicker(BuildContext context, WidgetRef ref) async {
    final l10n = AppLocalizations.of(context);
    final selected = ref.read(localeControllerProvider).value;
    await showAppBottomSheet<void>(
      context: context,
      builder: (context) => RadioGroup<String>(
        groupValue: selected?.value,
        onChanged: (value) {
          final tag = SupportedLocales.findByTag(value ?? '')?.tag;
          if (tag == null) return;
          ref.read(localeControllerProvider.notifier).selectLocale(tag);
          Navigator.of(context).pop();
        },
        child: ListView(
          shrinkWrap: true,
          children: [
            for (final locale in SupportedLocales.all)
              RadioListTile<String>(
                value: locale.tag.value,
                enabled: locale.isFullyTranslated,
                title: Text(locale.nativeName),
                secondary: locale.isFullyTranslated
                    ? null
                    : AppBadge(
                        label: l10n.commonComingSoon,
                        tone: AppBadgeTone.neutral,
                      ),
              ),
          ],
        ),
      ),
    );
  }
}

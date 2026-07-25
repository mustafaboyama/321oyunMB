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
import '../../../../app/providers/theme_providers.dart';
import '../../../../shared/presentation/widgets/language_selector.dart';

class SettingsScreen extends ConsumerWidget {
  const SettingsScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final session = ref.watch(authSessionProvider).value;
    final localeAsync = ref.watch(localeControllerProvider);
    final themeMode =
        ref.watch(themeModeControllerProvider).value ?? ThemeMode.system;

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
                onTap: () => showLanguagePickerSheet(context, ref),
              ),
              const Divider(),
              Padding(
                padding: const EdgeInsets.symmetric(vertical: AppSpacing.xs),
                child: Text(
                  l10n.settingsTheme,
                  style: Theme.of(context).textTheme.titleSmall,
                ),
              ),
              RadioGroup<ThemeMode>(
                groupValue: themeMode,
                onChanged: (mode) => ref
                    .read(themeModeControllerProvider.notifier)
                    .select(mode!),
                child: Column(
                  children: [
                    RadioListTile<ThemeMode>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.settingsThemeLight),
                      value: ThemeMode.light,
                    ),
                    RadioListTile<ThemeMode>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.settingsThemeDark),
                      value: ThemeMode.dark,
                    ),
                    RadioListTile<ThemeMode>(
                      contentPadding: EdgeInsets.zero,
                      title: Text(l10n.settingsThemeSystem),
                      value: ThemeMode.system,
                    ),
                  ],
                ),
              ),
              const Divider(),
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
}

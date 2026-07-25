import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/providers/core_providers.dart';

/// Company name + year + rights + ToS/Privacy links — company name and
/// legal URLs sourced from `EnvConfig`, never hardcoded. The year is
/// computed (`DateTime.now().year`), never a stale literal.
class ProfileFooter extends ConsumerWidget {
  const ProfileFooter({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(envConfigProvider);
    final companyName = env.companyName.isEmpty
        ? l10n.appName
        : env.companyName;
    final year = DateTime.now().year;
    final style = Theme.of(
      context,
    ).textTheme.bodySmall?.copyWith(color: AppColors.textSecondary);

    return Column(
      children: [
        Text('$companyName · $year', style: style, textAlign: TextAlign.center),
        Text(
          l10n.profileFooterRights,
          style: style,
          textAlign: TextAlign.center,
        ),
        const SizedBox(height: AppSpacing.xs),
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TextActionButton(
              label: l10n.settingsTermsOfService,
              onPressed: env.legalTermsUrl.isEmpty
                  ? null
                  : () => launchUrl(Uri.parse(env.legalTermsUrl)),
            ),
            TextActionButton(
              label: l10n.settingsPrivacyPolicy,
              onPressed: env.legalPrivacyUrl.isEmpty
                  ? null
                  : () => launchUrl(Uri.parse(env.legalPrivacyUrl)),
            ),
          ],
        ),
      ],
    );
  }
}

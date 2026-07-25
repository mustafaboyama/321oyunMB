import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:store_domain/store_domain.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/providers/core_providers.dart';
import '../../../../shared/platform_info.dart';

/// Opens the App Store (iOS) / Google Play (Android) / a web product
/// page, depending on platform — disabled with a "Coming soon" badge
/// whenever the relevant URL isn't configured (the app isn't published
/// to a store yet), never linking anywhere fake.
class RateAppCard extends ConsumerWidget {
  const RateAppCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);
    final env = ref.watch(envConfigProvider);
    final url = switch (currentPurchasePlatform()) {
      PurchasePlatform.appStore => env.appStoreUrl,
      PurchasePlatform.googlePlay => env.playStoreUrl,
      PurchasePlatform.web => env.gameWebsiteUrl,
    };
    final isAvailable = Uri.tryParse(url)?.hasScheme ?? false;

    return AppCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l10n.profileRateUsTitle,
            style: Theme.of(context).textTheme.titleMedium,
          ),
          const SizedBox(height: AppSpacing.xs),
          Text(
            l10n.profileRateUsBody,
            style: Theme.of(context).textTheme.bodySmall,
          ),
          const SizedBox(height: AppSpacing.sm),
          if (isAvailable)
            PrimaryButton(
              label: l10n.profileRateUsButton,
              onPressed: () => launchUrl(Uri.parse(url)),
            )
          else
            Row(
              children: [
                Expanded(
                  child: SecondaryButton(
                    label: l10n.profileRateUsButton,
                    onPressed: null,
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                AppBadge(label: l10n.commonComingSoon, tone: AppBadgeTone.info),
              ],
            ),
        ],
      ),
    );
  }
}

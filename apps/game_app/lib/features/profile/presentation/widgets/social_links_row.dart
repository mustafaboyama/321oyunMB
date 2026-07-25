import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../../../app/providers/core_providers.dart';

/// One icon button per configured social link — spec: hide any empty or
/// invalid link rather than showing a dead button. Renders nothing at
/// all if every link is unconfigured (today's default — no social config
/// is set yet, see `docs/unresolved-decisions.md`).
class SocialLinksRow extends ConsumerWidget {
  const SocialLinksRow({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final env = ref.watch(envConfigProvider);
    final l10n = AppLocalizations.of(context);

    final links = <(IconData, String)>[
      if (_isValidUrl(env.socialTwitterUrl))
        (Icons.flutter_dash, env.socialTwitterUrl),
      if (_isValidUrl(env.socialInstagramUrl))
        (Icons.camera_alt_outlined, env.socialInstagramUrl),
      if (_isValidUrl(env.socialDiscordUrl))
        (Icons.forum_outlined, env.socialDiscordUrl),
    ];
    if (links.isEmpty) return const SizedBox.shrink();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          l10n.profileSocialTitle,
          style: Theme.of(context).textTheme.titleSmall,
        ),
        const SizedBox(height: AppSpacing.sm),
        Row(
          children: [
            for (final (icon, url) in links)
              IconButton(
                icon: Icon(icon, color: AppColors.primaryGreenDark),
                onPressed: () => launchUrl(Uri.parse(url)),
              ),
          ],
        ),
      ],
    );
  }

  bool _isValidUrl(String value) => Uri.tryParse(value)?.hasScheme ?? false;
}

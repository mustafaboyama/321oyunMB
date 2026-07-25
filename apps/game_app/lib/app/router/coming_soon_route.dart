import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:localization/localization.dart';

/// Wraps `design_system`'s [ComingSoonPlaceholder] with a [Scaffold] for
/// every scaffolded-only feature route (clans, tournaments, friends,
/// online play, leaderboards, ...). One widget, reused by every such
/// route — see `docs/roadmap.md` for what's behind each one.
class ComingSoonRoute extends StatelessWidget {
  const ComingSoonRoute({
    required this.titleBuilder,
    required this.descriptionBuilder,
    this.icon = Icons.hourglass_top_outlined,
    super.key,
  });

  final String Function(AppLocalizations l10n) titleBuilder;
  final String Function(AppLocalizations l10n) descriptionBuilder;
  final IconData icon;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(titleBuilder(l10n))),
      body: SafeArea(
        child: ComingSoonPlaceholder(
          title: titleBuilder(l10n),
          previewLabel: l10n.commonPreview,
          description: descriptionBuilder(l10n),
          icon: icon,
        ),
      ),
    );
  }
}

import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../../../app/providers/core_providers.dart';
import '../../../../auth/presentation/widgets/auth_gate.dart';
import '../../game_catalog.dart';

class GameCatalogueScreen extends ConsumerWidget {
  const GameCatalogueScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final l10n = AppLocalizations.of(context);

    return Scaffold(
      appBar: AppBar(title: Text(l10n.gameCatalogTitle)),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: GridView.builder(
            padding: const EdgeInsets.all(AppSpacing.md),
            gridDelegate: const SliverGridDelegateWithMaxCrossAxisExtent(
              maxCrossAxisExtent: 280,
              mainAxisExtent: 160,
              crossAxisSpacing: AppSpacing.md,
              mainAxisSpacing: AppSpacing.md,
            ),
            itemCount: gameCatalog.length,
            itemBuilder: (context, index) {
              final entry = gameCatalog[index];
              return GameCard(
                title: gameCatalogTitle(l10n, entry.id),
                description: gameCatalogDescription(l10n, entry.id),
                icon: entry.icon,
                isPlayable: entry.isPlayable,
                statusLabel: entry.isPlayable
                    ? l10n.gameStatusPlayable
                    : l10n.gameStatusPreview,
                onTap: () async {
                  ref
                      .read(analyticsServiceProvider)
                      .track(AnalyticsEvent.gameSelected(gameId: entry.id));
                  if (!entry.isPlayable) {
                    context.push(entry.route);
                    return;
                  }
                  final allowed = await AuthGate.ensureAuthenticated(
                    context,
                    ref,
                    triggerAction: 'start_game:${entry.id}',
                  );
                  if (allowed && context.mounted) context.push(entry.route);
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

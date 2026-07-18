import 'package:app_core/app_core.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:localization/localization.dart';
import 'package:onboarding_domain/onboarding_domain.dart';

import '../../../../app/providers/core_providers.dart';

/// Interest display labels — one small, centralized mapping (like the
/// tutorial's), since `InterestCatalog` deliberately stores only stable
/// ids (spec §16), not localized text.
String interestLabel(InterestDefinition interest) => switch (interest.id) {
  'super_lig' => 'Süper Lig',
  'premier_league' => 'Premier League',
  'la_liga' => 'La Liga',
  'serie_a' => 'Serie A',
  'bundesliga' => 'Bundesliga',
  'ligue_1' => 'Ligue 1',
  'champions_league' => 'Champions League',
  'europa_league' => 'Europa League',
  'national_teams' => 'National teams',
  'transfers' => 'Transfers',
  'football_legends' => 'Football legends',
  'player_careers' => 'Player careers',
  'formations' => 'Formations',
  'football_statistics' => 'Football statistics',
  _ => interest.id,
};

class InterestsScreen extends ConsumerStatefulWidget {
  const InterestsScreen({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  ConsumerState<InterestsScreen> createState() => _InterestsScreenState();
}

class _InterestsScreenState extends ConsumerState<InterestsScreen> {
  final Set<String> _selected = {};

  Future<void> _finish() async {
    await ref
        .read(onboardingRepositoryProvider)
        .setSelectedInterestIds(_selected);
    await ref.read(onboardingRepositoryProvider).markInterestsPromptSeen();
    if (_selected.isNotEmpty) {
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.interestsSelected(count: _selected.length));
    }
    if (mounted) widget.onDone();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.interestsTitle),
        actions: [
          TextActionButton(label: l10n.interestsSkip, onPressed: _finish),
        ],
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  l10n.interestsSubtitle,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: AppSpacing.md),
                Expanded(
                  child: Wrap(
                    spacing: AppSpacing.sm,
                    runSpacing: AppSpacing.sm,
                    children: [
                      for (final interest in InterestCatalog.defaults)
                        FilterChip(
                          label: Text(interestLabel(interest)),
                          selected: _selected.contains(interest.id),
                          onSelected: (value) => setState(() {
                            value
                                ? _selected.add(interest.id)
                                : _selected.remove(interest.id);
                          }),
                        ),
                    ],
                  ),
                ),
                PrimaryButton(label: l10n.commonContinue, onPressed: _finish),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

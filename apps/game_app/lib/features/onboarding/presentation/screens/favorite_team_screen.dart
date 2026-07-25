import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:football_data/football_data.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/onboarding_providers.dart';

/// An on-demand favorite-team editor, reached from Profile's "Change"
/// action — no longer a mandatory post-registration onboarding step (see
/// `app_router.dart`'s doc comment), so unlike before it does not mark any
/// onboarding "prompt seen" flag; it just updates the profile and returns.
class FavoriteTeamScreen extends ConsumerStatefulWidget {
  const FavoriteTeamScreen({required this.onDone, super.key});

  final VoidCallback onDone;

  @override
  ConsumerState<FavoriteTeamScreen> createState() => _FavoriteTeamScreenState();
}

class _FavoriteTeamScreenState extends ConsumerState<FavoriteTeamScreen> {
  String _search = '';

  void _finish() {
    if (mounted) widget.onDone();
  }

  Future<void> _selectTeam(FootballTeam team) async {
    final session = ref.read(authSessionProvider).value;
    if (session is AuthenticatedSession) {
      await ref
          .read(profileRepositoryProvider)
          .updateFavoriteTeam(
            userId: session.user.internalId,
            favoriteTeamId: team.internalId,
          );
      ref
          .read(analyticsServiceProvider)
          .track(AnalyticsEvent.favoriteTeamSelected(teamId: team.internalId));
    }
    _finish();
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final teamsAsync = ref.watch(footballTeamsProvider);

    return Scaffold(
      appBar: AppBar(
        title: Text(l10n.favoriteTeamTitle),
        actions: [
          TextActionButton(label: l10n.favoriteTeamSkip, onPressed: _finish),
        ],
      ),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(AppSpacing.md),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      l10n.favoriteTeamSubtitle,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    const SizedBox(height: AppSpacing.sm),
                    AppTextField(
                      label: l10n.favoriteTeamSearchHint,
                      onChanged: (value) => setState(() => _search = value),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: teamsAsync.when(
                  loading: () => const LoadingStateView(),
                  error: (error, stackTrace) =>
                      ErrorStateView(message: l10n.errorUnknown),
                  data: (teams) {
                    final filtered = teams
                        .where(
                          (t) => t.name.toLowerCase().contains(
                            _search.toLowerCase(),
                          ),
                        )
                        .toList();
                    if (filtered.isEmpty) {
                      return EmptyStateView(title: l10n.errorNotFound);
                    }
                    return ListView.builder(
                      itemCount: filtered.length,
                      itemBuilder: (context, index) {
                        final team = filtered[index];
                        return ListTile(
                          leading: TeamCrestPlaceholder(
                            teamName: team.name,
                            teamId: team.internalId,
                          ),
                          title: Text(team.name),
                          onTap: () => _selectTeam(team),
                        );
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

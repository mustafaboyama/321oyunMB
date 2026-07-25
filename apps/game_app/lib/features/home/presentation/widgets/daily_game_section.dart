import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:energy_domain/energy_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/daily_game_providers.dart';
import '../../../../app/providers/energy_providers.dart';
import '../../../../app/widget_keys.dart';
import '../../../auth/presentation/widgets/auth_gate.dart';
import '../../../games/catalogue/game_catalog.dart';
import '../../../matches/match_lobby_args.dart';
import '../../../matches/presentation/widgets/insufficient_energy_sheet.dart';
import 'energy_strip_card.dart';
import 'game_mode_selector.dart';

/// The Günün Oyunu card and the "Hemen Oyna" button directly beneath it —
/// both read the *same* [dailyGameProvider] value and act on the *same*
/// `gameId` (spec: "Kart, Hemen Oyna butonu ve oyun route'u aynı gameId
/// üzerinden çalışmalı"), so they can never disagree about which game is
/// featured today.
class DailyGameSection extends ConsumerStatefulWidget {
  const DailyGameSection({super.key});

  @override
  ConsumerState<DailyGameSection> createState() => _DailyGameSectionState();
}

class _DailyGameSectionState extends ConsumerState<DailyGameSection> {
  bool _isLaunching = false;

  Future<void> _play(GameCatalogEntry entry) async {
    if (_isLaunching) return;
    ref
        .read(analyticsServiceProvider)
        .track(AnalyticsEvent.playNowTapped(gameId: entry.id));
    setState(() => _isLaunching = true);
    try {
      // Existing access-control system preserved (spec: "Kullanıcının
      // oyuna erişim şartları varsa mevcut kontrol sistemi korunmalı") —
      // the same gate every other "start a game" action in the app goes
      // through.
      final allowed = await AuthGate.ensureAuthenticated(
        context,
        ref,
        triggerAction: 'daily_game:${entry.id}',
      );
      if (!allowed || !mounted) return;

      final session = ref.read(authSessionProvider).value;
      if (session is! AuthenticatedSession) return;
      final userId = session.user.internalId.value;

      final mode =
          ref.read(matchModeSelectionControllerProvider).value ??
          MatchMode.unranked;
      final config = ref.read(energyEconomyConfigProvider);
      final cost = mode == MatchMode.ranked
          ? config.rankedMatchCost
          : config.unrankedMatchCost;
      // Unique per attempt (not reused across retries) — this app has no
      // automatic request-retry mechanism today, so a fresh id per tap is
      // correct; the [_isLaunching] guard above is what stops a fast
      // double-tap from spending twice. `spendEnergy`/`refundEnergy`
      // still key off this id so the same guarantee holds the moment a
      // real network layer with retries exists.
      final requestId =
          'match-${entry.id}-${DateTime.now().microsecondsSinceEpoch}';

      try {
        await ref
            .read(energyRepositoryProvider)
            .spendEnergy(
              userId: userId,
              amount: cost,
              requestId: requestId,
              relatedMatchId: requestId,
            );
      } on InsufficientEnergyException catch (e) {
        if (mounted) {
          await _offerInsufficientEnergyChoice(
            available: e.available,
            required: e.requiredAmount,
          );
        }
        return;
      }
      ref.invalidate(energyStateProvider);

      try {
        // Energy is already spent — from here, pairing/settlement (and
        // any refund if pairing itself fails) is owned by
        // `MatchLobbyScreen`, reusing this same `requestId` as the
        // match's `matchId` so both stay tied to one attempt. The lobby
        // pushes the existing, unmodified single-player screen for
        // `entry.route` once an opponent is paired — the route/game
        // screens themselves are untouched.
        if (mounted) {
          context.push(
            '/matches/lobby',
            extra: MatchLobbyArgs(
              gameId: entry.id,
              targetRoute: entry.route,
              mode: mode,
              matchId: requestId,
            ),
          );
        }
      } catch (_) {
        // Guards the (currently unreachable in the mock) case where even
        // navigating to the lobby itself throws before it can take over
        // refund responsibility.
        await ref
            .read(energyRepositoryProvider)
            .refundEnergy(userId: userId, requestId: requestId);
        ref.invalidate(energyStateProvider);
        rethrow;
      }
    } finally {
      if (mounted) setState(() => _isLaunching = false);
    }
  }

  Future<void> _offerInsufficientEnergyChoice({
    required int available,
    required int required,
  }) async {
    final choice = await showInsufficientEnergySheet(
      context: context,
      available: available,
      required: required,
    );
    if (!mounted) return;
    switch (choice) {
      case InsufficientEnergyChoice.watchAd:
        await watchRewardedAdForEnergy(ref);
      case InsufficientEnergyChoice.market:
        if (mounted) context.push('/market');
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final dailyGameAsync = ref.watch(dailyGameProvider);

    // Fires exactly once per *resolved value change* (Riverpod only
    // invokes a `ref.listen` callback on an actual state transition, not
    // on every rebuild) — not personal data, just which game and whether
    // it was an automatic or manual pick.
    ref.listen(dailyGameProvider, (previous, next) {
      final selection = next.value;
      if (selection != null) {
        ref
            .read(analyticsServiceProvider)
            .track(
              AnalyticsEvent.dailyGameViewed(
                gameId: selection.gameId,
                source: selection.source.name,
              ),
            );
      }
    });

    return dailyGameAsync.when(
      loading: () => Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const _DailyGameSkeletonCard(),
          const SizedBox(height: AppSpacing.sm),
          PrimaryGameButton(
            label: l10n.homePlayNowButton,
            isLoading: true,
            onPressed: null,
          ),
        ],
      ),
      // A real backend could fail here; the mock repository never does,
      // but the empty state below is the same UI a network error would
      // show — a clear message, never a crash (spec: "Aktif oyun
      // bulunamazsa uygulama çökmemeli; anlaşılır boş durum/hata mesajı
      // gösterilmeli").
      error: (error, stackTrace) => _DailyGameMessageBlock(
        icon: Icons.error_outline,
        title: l10n.errorUnknown,
        body: null,
        buttonLabel: l10n.homePlayNowButton,
      ),
      data: (selection) {
        final entry = selection == null ? null : _findEntry(selection.gameId);
        if (selection == null || entry == null) {
          return _DailyGameMessageBlock(
            icon: Icons.sports_soccer_outlined,
            title: l10n.homeDailyGameEmptyTitle,
            body: l10n.homeDailyGameEmptyBody,
            buttonLabel: l10n.homePlayNowButton,
          );
        }

        return Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            _DailyGameHeroCard(
              key: homeDailyGameCardKey,
              gameId: entry.id,
              title: gameCatalogTitle(l10n, entry.id),
              description: gameCatalogDescription(l10n, entry.id),
              icon: entry.icon,
              statusLabel: l10n.homeDailyGameLabel,
              onTap: _isLaunching ? null : () => _play(entry),
            ),
            const SizedBox(height: AppSpacing.sm),
            const EnergyStripCard(),
            const SizedBox(height: AppSpacing.sm),
            const GameModeSelector(),
            const SizedBox(height: AppSpacing.sm),
            PrimaryGameButton(
              key: homePlayNowButtonKey,
              label: l10n.homePlayNowButton,
              isLoading: _isLaunching,
              onPressed: () => _play(entry),
            ),
          ],
        );
      },
    );
  }

  /// `gameCatalog.firstWhere` would throw if a stored `gameId` (e.g. an
  /// admin-set manual override, or a game removed from the catalogue
  /// after being set as today's automatic pick) no longer matches
  /// anything — this returns `null` instead, so the caller can fall back
  /// to the empty state rather than crashing.
  GameCatalogEntry? _findEntry(String gameId) {
    for (final entry in gameCatalog) {
      if (entry.id == gameId) return entry;
    }
    return null;
  }
}

/// The featured Daily Game card — a gradient "hero" treatment (spec
/// feedback: the plain card read as "too flat" next to the reference
/// material) built entirely from existing tokens
/// (`AppColors.primaryGreen`/`primaryGreenDark`, no new palette), with a
/// one-shot fade+scale entrance animation that replays only when
/// [gameId] actually changes (daily rotation advancing, or an admin
/// override) — never on an unrelated rebuild. Deliberately a bespoke
/// widget here rather than a change to the shared `GameCard` (used
/// unmodified everywhere else, e.g. the game catalogue grid), so this
/// visual treatment can't leak into screens that were not asked for it.
class _DailyGameHeroCard extends StatelessWidget {
  const _DailyGameHeroCard({
    required this.gameId,
    required this.title,
    required this.description,
    required this.icon,
    required this.statusLabel,
    required this.onTap,
    super.key,
  });

  final String gameId;
  final String title;
  final String description;
  final IconData icon;
  final String statusLabel;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final reduceMotion = MediaQuery.of(context).disableAnimations;

    return TweenAnimationBuilder<double>(
      key: ValueKey(gameId),
      tween: Tween(begin: reduceMotion ? 1 : 0, end: 1),
      duration: const Duration(milliseconds: 420),
      curve: Curves.easeOutCubic,
      builder: (context, t, child) => Opacity(
        opacity: t.clamp(0.0, 1.0),
        child: Transform.scale(scale: 0.96 + (0.04 * t), child: child),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          onTap: onTap,
          child: ClipRRect(
            borderRadius: BorderRadius.circular(AppRadius.xl),
            child: Container(
              padding: const EdgeInsets.all(AppSpacing.lg),
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [AppColors.primaryGreen, AppColors.primaryGreenDark],
                ),
                boxShadow: AppShadows.medium,
              ),
              child: Stack(
                children: [
                  Positioned(
                    top: -30,
                    right: -30,
                    child: Container(
                      width: 130,
                      height: 130,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: AppColors.surface.withValues(alpha: 0.08),
                      ),
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Container(
                            width: 34,
                            height: 34,
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color: AppColors.surface.withValues(alpha: 0.16),
                              shape: BoxShape.circle,
                            ),
                            child: Icon(
                              icon,
                              size: 18,
                              color: AppColors.surface,
                            ),
                          ),
                          const SizedBox(width: AppSpacing.sm),
                          Text(
                            statusLabel.toUpperCase(),
                            style: Theme.of(context).textTheme.labelSmall
                                ?.copyWith(
                                  color: AppColors.surface.withValues(
                                    alpha: 0.8,
                                  ),
                                  fontWeight: FontWeight.w700,
                                  letterSpacing: 0.8,
                                ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.sm),
                      Text(
                        title,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.headlineSmall
                            ?.copyWith(
                              color: AppColors.surface,
                              fontWeight: FontWeight.w900,
                            ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        description,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: Theme.of(context).textTheme.bodySmall?.copyWith(
                          color: AppColors.surface.withValues(alpha: 0.85),
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DailyGameMessageBlock extends StatelessWidget {
  const _DailyGameMessageBlock({
    required this.icon,
    required this.title,
    required this.body,
    required this.buttonLabel,
  });

  final IconData icon;
  final String title;
  final String? body;
  final String buttonLabel;

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          key: homeDailyGameCardKey,
          padding: const EdgeInsets.all(AppSpacing.md),
          decoration: BoxDecoration(
            color: AppColors.surfaceMint,
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: AppColors.border),
          ),
          child: Row(
            children: [
              Icon(icon, color: AppColors.primaryGreenDark),
              const SizedBox(width: AppSpacing.sm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      title,
                      style: Theme.of(context).textTheme.bodyLarge,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    if (body != null)
                      Text(
                        body!,
                        style: Theme.of(context).textTheme.bodySmall,
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                      ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.sm),
        // Disabled rather than hidden: the button's position stays
        // predictable, and it communicates "this is where Play Now
        // lives" even while there's nothing to play.
        PrimaryGameButton(
          key: homePlayNowButtonKey,
          label: buttonLabel,
          onPressed: null,
        ),
      ],
    );
  }
}

class _DailyGameSkeletonCard extends StatelessWidget {
  const _DailyGameSkeletonCard();

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(AppSpacing.md),
      decoration: BoxDecoration(
        color: AppColors.surfaceMint,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: AppColors.border),
      ),
      child: const Row(
        children: [
          SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(strokeWidth: 2),
          ),
        ],
      ),
    );
  }
}

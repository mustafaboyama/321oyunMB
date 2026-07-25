import 'package:app_core/app_core.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:energy_domain/energy_domain.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

import '../../../../../app/providers/auth_providers.dart';
import '../../../../../app/providers/core_providers.dart';
import '../../../../../app/providers/energy_providers.dart';
import '../../../../../app/providers/rating_providers.dart';
import '../../../../auth/presentation/widgets/auth_gate.dart';
import '../../../../matches/match_lobby_args.dart';
import '../../../../matches/presentation/widgets/insufficient_energy_sheet.dart';
import '../../../common/practice_game_args.dart';
import '../../../common/presentation/widgets/practice_mode_sheet.dart';
import '../../game_catalog.dart';

/// Below this width, two columns of [GameCard] (now taller and richer —
/// hero icon tile, duration/record chips — than before) would be too
/// cramped to read comfortably; a single column stays fully readable
/// down to the narrowest supported phone widths instead.
const double _twoColumnBreakpoint = 360;

class GameCatalogueScreen extends ConsumerStatefulWidget {
  const GameCatalogueScreen({super.key});

  @override
  ConsumerState<GameCatalogueScreen> createState() =>
      _GameCatalogueScreenState();
}

class _GameCatalogueScreenState extends ConsumerState<GameCatalogueScreen> {
  // Guards the Online path's energy-spend + navigate sequence against a
  // double-tap while it's mid-flight — same guard/shape as
  // `DailyGameSection._isLaunching`, whose energy-spend-then-push-to-lobby
  // block this mirrors.
  bool _isLaunching = false;

  Future<void> _onGameTapped(GameCatalogEntry entry) async {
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
    if (!allowed || !mounted) return;

    final mode = await showPracticeModeSheet(context);
    if (mode == null || !mounted) return;

    switch (mode) {
      case PracticeMode.single:
        context.push(entry.route);
      case PracticeMode.hotSeat:
        context.push(
          entry.route,
          extra: const PracticeGameArgs(mode: PracticeMode.hotSeat),
        );
      case PracticeMode.online:
        await _launchOnlineMatch(entry);
    }
  }

  /// Online mode reuses the existing Ranked/Unranked match flow verbatim
  /// (`MatchLobbyScreen`, `RealtimeGameRepository`, its bot-simulated
  /// opponent) — always [MatchMode.unranked] here (never touches Elo),
  /// so any of the 6 games can be played online, not just today's
  /// featured Daily Game. Copies `DailyGameSection._play`'s
  /// energy-spend-then-push-to-lobby block exactly, parameterized by the
  /// tapped [entry] instead of the fixed daily-game entry.
  Future<void> _launchOnlineMatch(GameCatalogEntry entry) async {
    if (_isLaunching) return;
    setState(() => _isLaunching = true);
    try {
      final session = ref.read(authSessionProvider).value;
      if (session is! AuthenticatedSession) return;
      final userId = session.user.internalId.value;

      final cost = ref.read(energyEconomyConfigProvider).unrankedMatchCost;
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
          await showInsufficientEnergySheet(
            context: context,
            available: e.available,
            required: e.requiredAmount,
          );
        }
        return;
      }
      ref.invalidate(energyStateProvider);

      try {
        if (mounted) {
          context.push(
            '/matches/lobby',
            extra: MatchLobbyArgs(
              gameId: entry.id,
              targetRoute: entry.route,
              mode: MatchMode.unranked,
              matchId: requestId,
            ),
          );
        }
      } catch (_) {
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

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final bestScores = ref.watch(gameBestScoresProvider).value ?? const {};

    return Scaffold(
      appBar: AppBar(title: Text(l10n.gameCatalogTitle)),
      body: SafeArea(
        child: ResponsivePageContainer(
          child: LayoutBuilder(
            builder: (context, constraints) {
              final columns = constraints.maxWidth < _twoColumnBreakpoint
                  ? 1
                  : 2;
              return GridView.builder(
                padding: const EdgeInsets.all(AppSpacing.md),
                gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
                  crossAxisCount: columns,
                  mainAxisExtent: GameCard.preferredHeight,
                  crossAxisSpacing: AppSpacing.md,
                  mainAxisSpacing: AppSpacing.md,
                ),
                itemCount: gameCatalog.length,
                itemBuilder: (context, index) {
                  final entry = gameCatalog[index];
                  final status = entry.isPlayable
                      ? GameCardStatus.active
                      : GameCardStatus.comingSoon;
                  return GameCard(
                    index: index,
                    title: gameCatalogTitle(l10n, entry.id),
                    description: gameCatalogDescription(l10n, entry.id),
                    icon: entry.icon,
                    status: status,
                    statusLabel: entry.isPlayable
                        ? l10n.gameStatusPlayable
                        : l10n.gameStatusPreview,
                    duration: entry.duration,
                    bestScore: bestScores[entry.id],
                    onTap: () => _onGameTapped(entry),
                  );
                },
              );
            },
          ),
        ),
      ),
    );
  }
}

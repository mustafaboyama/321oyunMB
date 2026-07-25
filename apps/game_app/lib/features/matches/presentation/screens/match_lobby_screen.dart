import 'dart:async';

import 'package:auth_domain/auth_domain.dart';
import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_engine/game_engine.dart';
import 'package:go_router/go_router.dart';
import 'package:leaderboard_domain/leaderboard_domain.dart';
import 'package:localization/localization.dart';
import 'package:profile_domain/profile_domain.dart' as profile_domain;
import 'package:realtime_domain/realtime_domain.dart';
import 'package:shared_models/shared_models.dart';

import '../../../../app/providers/auth_providers.dart';
import '../../../../app/providers/core_providers.dart';
import '../../../../app/providers/energy_providers.dart';
import '../../../../app/providers/rating_providers.dart';
import '../../game_result_observers.dart';
import '../../match_lobby_args.dart';
import '../../synthetic_opponent_score.dart';

/// Pairs the user with an opponent (today: the existing bot simulator —
/// `RealtimeGameRepository`/`Room`/`RoomPhase`, reused exactly as-is,
/// with zero changes to `realtime_domain`), plays the visible 3-2-1
/// start countdown, then pushes the **existing, unmodified**
/// single-player screen for the chosen game. This screen stays mounted
/// underneath that pushed route and observes its `ScoreResult` from the
/// outside (`watchGameResult`) to settle the match — see
/// `docs/matches-and-rating.md`.
class MatchLobbyScreen extends ConsumerStatefulWidget {
  const MatchLobbyScreen({required this.args, super.key});

  final MatchLobbyArgs args;

  @override
  ConsumerState<MatchLobbyScreen> createState() => _MatchLobbyScreenState();
}

class _MatchLobbyScreenState extends ConsumerState<MatchLobbyScreen> {
  StreamSubscription<Room>? _roomSubscription;
  Room? _room;
  String? _userId;
  bool _readiedUp = false;
  bool _gameLaunched = false;
  bool _settled = false;
  bool _cancelling = false;
  MatchRecord? _matchRecord;

  static const _botPlayerId = 'bot';

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) => _startPairing());
  }

  @override
  void dispose() {
    _roomSubscription?.cancel();
    super.dispose();
  }

  Future<void> _startPairing() async {
    final session = ref.read(authSessionProvider).value;
    if (session is! AuthenticatedSession) return;
    _userId = session.user.internalId.value;

    try {
      final room = await ref
          .read(realtimeGameRepositoryProvider)
          .createRoom(hostUserId: _userId!, gameId: widget.args.gameId);
      if (!mounted) return;
      setState(() => _room = room);
      _roomSubscription = ref
          .read(realtimeGameRepositoryProvider)
          .observeRoom(room.roomId)
          .listen(_onRoomUpdate);
    } catch (_) {
      await _cancelAndRefund();
    }
  }

  void _onRoomUpdate(Room room) {
    if (!mounted) return;
    setState(() => _room = room);

    // Ready up the moment the room is full — must wait until the
    // opponent has actually joined, since the simulator only schedules
    // the bot's own ready-up in response to *our* `setReady` call, and
    // only if the bot is already a member at that moment.
    if (room.isFull &&
        !_readiedUp &&
        room.phase == RoomPhase.waitingForPlayers) {
      _readiedUp = true;
      ref
          .read(realtimeGameRepositoryProvider)
          .setReady(roomId: room.roomId, userId: _userId!, isReady: true);
    }
  }

  Future<void> _cancelAndRefund() async {
    if (_cancelling) return;
    _cancelling = true;
    final userId = _userId;
    if (userId != null) {
      await ref
          .read(matchSettlementRepositoryProvider)
          .cancelMatch(
            matchId: widget.args.matchId,
            gameId: widget.args.gameId,
            mode: widget.args.mode,
            playerAId: userId,
            playerBId: _botPlayerId,
          );
      await ref
          .read(energyRepositoryProvider)
          .refundEnergy(userId: userId, requestId: widget.args.matchId);
      ref.invalidate(energyStateProvider);
    }
    if (mounted) context.pop();
  }

  Future<void> _settle(ScoreResult humanResult) async {
    if (_settled) return;
    final userId = _userId;
    final room = _room;
    if (userId == null || room == null) return;
    _settled = true;

    final botScore = syntheticOpponentScore(
      seed: room.matchSeed.value,
      maxPlausiblePoints: humanResult.maxPoints,
    );
    final isDraw = humanResult.points == botScore;

    final record = await ref
        .read(matchSettlementRepositoryProvider)
        .settleMatch(
          matchId: widget.args.matchId,
          gameId: widget.args.gameId,
          mode: widget.args.mode,
          playerAId: userId,
          playerBId: _botPlayerId,
          scoreA: humanResult.points,
          scoreB: botScore,
          isDraw: isDraw,
        );

    final outcome = isDraw
        ? profile_domain.MatchOutcome.draw
        : (humanResult.points > botScore
              ? profile_domain.MatchOutcome.win
              : profile_domain.MatchOutcome.loss);
    await ref
        .read(profileRepositoryProvider)
        .recordMatchResult(
          userId: InternalId(userId),
          outcome: outcome,
          scoreForUser: humanResult.points,
        );
    ref
      ..invalidate(rankedEloProvider)
      ..invalidate(tournamentEloProvider);

    if (mounted) setState(() => _matchRecord = record);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final humanResult = watchGameResult(ref, widget.args.gameId);
    if (humanResult != null && !_settled) {
      WidgetsBinding.instance.addPostFrameCallback((_) => _settle(humanResult));
    }

    final matchRecord = _matchRecord;
    if (matchRecord != null && _userId != null) {
      return _MatchResultView(
        record: matchRecord,
        userId: _userId!,
        mode: widget.args.mode,
      );
    }

    final room = _room;
    final readyToStart =
        room != null &&
        (room.phase == RoomPhase.countdown ||
            room.phase == RoomPhase.inProgress);

    return PopScope(
      canPop: _gameLaunched || matchRecord != null,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) _cancelAndRefund();
      },
      child: Scaffold(
        body: SafeArea(
          child: Stack(
            children: [
              Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(),
                    const SizedBox(height: AppSpacing.md),
                    Text(
                      l10n.matchLobbySearchingOpponent,
                      style: Theme.of(context).textTheme.bodyMedium,
                    ),
                    if (!readyToStart) ...[
                      const SizedBox(height: AppSpacing.lg),
                      TextActionButton(
                        label: l10n.commonCancel,
                        onPressed: _cancelAndRefund,
                      ),
                    ],
                  ],
                ),
              ),
              if (readyToStart)
                StartCountdownOverlay(
                  goLabel: l10n.startCountdownGo,
                  onFinished: () {
                    if (_gameLaunched || !mounted) return;
                    _gameLaunched = true;
                    context.push(widget.args.targetRoute);
                  },
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MatchResultView extends StatelessWidget {
  const _MatchResultView({
    required this.record,
    required this.userId,
    required this.mode,
  });

  final MatchRecord record;
  final String userId;
  final MatchMode mode;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final isPlayerA = record.playerAId == userId;
    final userScore = isPlayerA ? record.scoreA : record.scoreB;
    final opponentScore = isPlayerA ? record.scoreB : record.scoreA;
    final ratingBefore = isPlayerA
        ? record.playerARatingBefore
        : record.playerBRatingBefore;
    final ratingAfter = isPlayerA
        ? record.playerARatingAfter
        : record.playerBRatingAfter;
    final delta = ratingAfter - ratingBefore;

    final resultLabel = userScore == opponentScore
        ? l10n.matchResultDraw
        : (userScore > opponentScore
              ? l10n.matchResultWin
              : l10n.matchResultLoss);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpacing.lg),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  resultLabel,
                  style: Theme.of(context).textTheme.headlineSmall,
                ),
                const SizedBox(height: AppSpacing.sm),
                Text(
                  '$userScore - $opponentScore',
                  style: Theme.of(context).textTheme.titleLarge,
                ),
                if (mode != MatchMode.unranked && delta != 0) ...[
                  const SizedBox(height: AppSpacing.sm),
                  Text(
                    l10n.matchResultEloChange(delta > 0 ? '+$delta' : '$delta'),
                    style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                      color: delta > 0 ? AppColors.success : AppColors.error,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
                const SizedBox(height: AppSpacing.lg),
                PrimaryButton(
                  label: l10n.matchResultBackToHome,
                  onPressed: () => GoRouter.of(context).go('/home'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

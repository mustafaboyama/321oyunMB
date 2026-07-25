import 'package:equatable/equatable.dart';
import 'package:game_engine/game_engine.dart';

/// How many rounds a same-device hot-seat match lasts. A plain top-level
/// `const`, matching the existing per-file `const Duration ...TimeLimit`
/// convention each game controller already uses — easy to bump later.
const int hotSeatRoundsPerMatch = 5;

/// Where a hot-seat round currently is. Player 1 answers first
/// ([playerOneTurn]); their result is held back (never rendered) while the
/// phone is handed off ([handoff]); Player 2 then answers the identical
/// question fresh ([playerTwoTurn]); both results reveal together
/// ([roundReveal]); once [HotSeatSession.totalRounds] is reached, the match
/// ends ([matchComplete]).
enum HotSeatPhase {
  playerOneTurn,
  handoff,
  playerTwoTurn,
  roundReveal,
  matchComplete,
}

/// Same-device "pass the phone" 2-player state machine, shared by all 6
/// practice games. Purposefully plain/immutable (not Riverpod-provided) —
/// each game screen owns one as local `State` (like the existing
/// `_showStartCountdown` field), mutating it via `setState` around these
/// transition methods. Round/score bookkeeping only; question
/// generation/scoring stays entirely in each game's own controller — this
/// class only ever hands out the [roundSeed] both players' questions must
/// be generated with so they see the exact same question.
final class HotSeatSession extends Equatable {
  const HotSeatSession._({
    required this.totalRounds,
    required this.currentRound,
    required this.phase,
    required this.roundSeed,
    required this.scores,
    required this.pendingFirstResult,
    required this.lastRoundResults,
  });

  factory HotSeatSession.start({int totalRounds = hotSeatRoundsPerMatch}) =>
      HotSeatSession._(
        totalRounds: totalRounds,
        currentRound: 1,
        phase: HotSeatPhase.playerOneTurn,
        roundSeed: MatchSeed.generate(),
        scores: const [0, 0],
        pendingFirstResult: null,
        lastRoundResults: null,
      );

  final int totalRounds;
  final int currentRound;
  final HotSeatPhase phase;

  /// Both players' questions this round must be generated with this exact
  /// seed (`controller.restartWithSeed(roundSeed)`) so they see the
  /// identical question.
  final MatchSeed roundSeed;

  /// `[player1Total, player2Total]`, updated once a round's both answers
  /// are in (`afterSecondPlayerAnswer`).
  final List<int> scores;

  /// Player 1's result for the current round, held back so it's never
  /// rendered until Player 2 has also answered (`afterFirstPlayerAnswer`
  /// sets it; `afterSecondPlayerAnswer`/`continueAfterReveal` clear it).
  final ScoreResult? pendingFirstResult;

  /// `(player1, player2)` for the just-completed round — only non-null
  /// during [HotSeatPhase.roundReveal] (and [HotSeatPhase.matchComplete],
  /// harmlessly, since it's simply not read there).
  final (ScoreResult, ScoreResult)? lastRoundResults;

  bool get isMatchComplete => phase == HotSeatPhase.matchComplete;

  /// `1`/`2` if the match is over and one player scored higher overall,
  /// `null` while still in progress or on a final tie.
  int? get winningPlayer {
    if (!isMatchComplete || scores[0] == scores[1]) return null;
    return scores[0] > scores[1] ? 1 : 2;
  }

  /// Player 1 just submitted [result] — move to the hand-off step without
  /// ever surfacing it to Player 2.
  HotSeatSession afterFirstPlayerAnswer(ScoreResult result) => HotSeatSession._(
    totalRounds: totalRounds,
    currentRound: currentRound,
    phase: HotSeatPhase.handoff,
    roundSeed: roundSeed,
    scores: scores,
    pendingFirstResult: result,
    lastRoundResults: lastRoundResults,
  );

  /// Hand-off screen dismissed — Player 2's turn, same [roundSeed].
  HotSeatSession beginSecondPlayerTurn() => HotSeatSession._(
    totalRounds: totalRounds,
    currentRound: currentRound,
    phase: HotSeatPhase.playerTwoTurn,
    roundSeed: roundSeed,
    scores: scores,
    pendingFirstResult: pendingFirstResult,
    lastRoundResults: lastRoundResults,
  );

  /// Player 2 just submitted [result] — tally the round and reveal both.
  HotSeatSession afterSecondPlayerAnswer(ScoreResult result) {
    final first = pendingFirstResult;
    if (first == null) return this; // Defensive: should never happen.
    return HotSeatSession._(
      totalRounds: totalRounds,
      currentRound: currentRound,
      phase: HotSeatPhase.roundReveal,
      roundSeed: roundSeed,
      scores: [scores[0] + first.points, scores[1] + result.points],
      pendingFirstResult: pendingFirstResult,
      lastRoundResults: (first, result),
    );
  }

  /// Reveal dismissed — either the next round (a fresh [roundSeed]) or,
  /// once [totalRounds] is reached, the match is over.
  HotSeatSession continueAfterReveal() {
    if (currentRound >= totalRounds) {
      return HotSeatSession._(
        totalRounds: totalRounds,
        currentRound: currentRound,
        phase: HotSeatPhase.matchComplete,
        roundSeed: roundSeed,
        scores: scores,
        pendingFirstResult: null,
        lastRoundResults: lastRoundResults,
      );
    }
    return HotSeatSession._(
      totalRounds: totalRounds,
      currentRound: currentRound + 1,
      phase: HotSeatPhase.playerOneTurn,
      roundSeed: MatchSeed.generate(),
      scores: scores,
      pendingFirstResult: null,
      lastRoundResults: null,
    );
  }

  @override
  List<Object?> get props => [
    totalRounds,
    currentRound,
    phase,
    roundSeed,
    scores,
    pendingFirstResult,
    lastRoundResults,
  ];
}

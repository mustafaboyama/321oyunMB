import 'package:equatable/equatable.dart';

import 'score_result.dart';

/// The outcome of one completed match. Produced today only by the local,
/// single-player/offline-practice engine — spec §24/§27 is explicit that
/// this must never be trusted as the final word once any ranked/online
/// mode exists: a future server must independently validate or recompute
/// it from submitted answers, using the same [ScoringStrategy] classes
/// (see `docs/security.md`, `docs/game-rules.md`).
final class GameResult extends Equatable {
  const GameResult({
    required this.matchId,
    required this.gameId,
    required this.questionResults,
    required this.completedAt,
  });

  final String matchId;
  final String gameId;
  final List<ScoreResult> questionResults;
  final DateTime completedAt;

  int get totalScore => questionResults.fold(0, (sum, r) => sum + r.points);
  int get maxPossibleScore =>
      questionResults.fold(0, (sum, r) => sum + r.maxPoints);
  int get correctCount => questionResults.where((r) => r.isCorrect).length;

  @override
  List<Object?> get props => [matchId, gameId, questionResults, completedAt];
}

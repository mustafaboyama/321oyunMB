import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_engine/game_engine.dart';

import '../../../../../app/providers/core_providers.dart';

/// A controller-level constant (matching `careerBreakpointTimeLimit`,
/// `oneClubPlayersTimeLimit`, `teamIntersectionTimeLimit`, ...) for a
/// multiple-choice "missing club" guess — a distinct game from
/// `career_route`'s scaffolded-only "Transfer Chain" concept, which still
/// has no implementation.
const Duration missingClubTimeLimit = Duration(seconds: 20);

const MultipleChoiceScoringStrategy _scoringStrategy =
    MultipleChoiceScoringStrategy();

final class MissingClubState extends Equatable {
  const MissingClubState({
    required this.question,
    required this.startedAt,
    this.result,
  });

  final MissingClubQuestion question;
  final DateTime startedAt;
  final ScoreResult? result;

  bool get isAnswered => result != null;

  @override
  List<Object?> get props => [question, startedAt, result];
}

final class MissingClubController extends AsyncNotifier<MissingClubState> {
  @override
  Future<MissingClubState> build() => _newQuestion();

  Future<MissingClubState> _newQuestion([MatchSeed? seed]) async {
    final question = await ref
        .read(missingClubGeneratorProvider)
        .generate(seed ?? MatchSeed.generate());
    return MissingClubState(question: question, startedAt: DateTime.now());
  }

  void submit(String teamId) {
    final current = state.value;
    if (current == null || current.isAnswered) return;
    final result = _scoringStrategy.score(
      answer: teamId,
      expected: current.question.correctTeamId,
      elapsed: DateTime.now().difference(current.startedAt),
      timeLimit: missingClubTimeLimit,
    );
    state = AsyncData(
      MissingClubState(
        question: current.question,
        startedAt: current.startedAt,
        result: result,
      ),
    );
  }

  /// Called when the ring reaches zero with no option chosen.
  void timeOut() {
    final current = state.value;
    if (current == null || current.isAnswered) return;
    state = AsyncData(
      MissingClubState(
        question: current.question,
        startedAt: current.startedAt,
        result: ScoreResult(
          points: 0,
          maxPoints:
              _scoringStrategy.basePoints + _scoringStrategy.maxSpeedBonus,
          isCorrect: false,
        ),
      ),
    );
  }

  Future<void> nextQuestion() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_newQuestion);
  }

  /// Same-device hot-seat mode: regenerates the question from an explicit
  /// [seed] instead of a fresh random one, so Player 2 sees the exact
  /// question Player 1 just answered (see `HotSeatSession`).
  Future<void> restartWithSeed(MatchSeed seed) async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(() => _newQuestion(seed));
  }
}

final missingClubControllerProvider =
    AsyncNotifierProvider<MissingClubController, MissingClubState>(
      MissingClubController.new,
    );

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_engine/game_engine.dart';

import '../../../../../app/providers/core_providers.dart';

const Duration oneClubPlayersTimeLimit = Duration(seconds: 3);

final class OneClubPlayersState extends Equatable {
  const OneClubPlayersState({
    required this.question,
    required this.startedAt,
    this.result,
  });

  final OneClubPlayersQuestion question;
  final DateTime startedAt;
  final ScoreResult? result;

  bool get isAnswered => result != null;

  @override
  List<Object?> get props => [question, startedAt, result];
}

final class OneClubPlayersController
    extends AsyncNotifier<OneClubPlayersState> {
  @override
  Future<OneClubPlayersState> build() => _newQuestion();

  Future<OneClubPlayersState> _newQuestion([MatchSeed? seed]) async {
    final question = await ref
        .read(oneClubPlayersGeneratorProvider)
        .generate(seed ?? MatchSeed.generate());
    return OneClubPlayersState(question: question, startedAt: DateTime.now());
  }

  void answer(bool userAnswer) {
    final current = state.value;
    if (current == null || current.isAnswered) return;
    const strategy = YesNoScoringStrategy();
    final result = strategy.score(
      answer: userAnswer,
      expected: current.question.correctAnswer,
      elapsed: DateTime.now().difference(current.startedAt),
      timeLimit: oneClubPlayersTimeLimit,
    );
    state = AsyncData(
      OneClubPlayersState(
        question: current.question,
        startedAt: current.startedAt,
        result: result,
      ),
    );
  }

  /// Called when the 3-second timer runs out with no answer given —
  /// scores as incorrect regardless of the true answer.
  void timeOut() {
    final current = state.value;
    if (current == null || current.isAnswered) return;
    state = AsyncData(
      OneClubPlayersState(
        question: current.question,
        startedAt: current.startedAt,
        result: const ScoreResult(points: 0, maxPoints: 150, isCorrect: false),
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

final oneClubPlayersControllerProvider =
    AsyncNotifierProvider<OneClubPlayersController, OneClubPlayersState>(
      OneClubPlayersController.new,
    );

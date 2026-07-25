import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_engine/game_engine.dart';

import '../../../../../app/providers/core_providers.dart';

const Duration careerBreakpointTimeLimit = Duration(seconds: 30);

const ClosestEstimateScoringStrategy _scoringStrategy =
    ClosestEstimateScoringStrategy();

final class CareerBreakpointState extends Equatable {
  const CareerBreakpointState({
    required this.question,
    required this.startedAt,
    this.result,
  });

  final CareerBreakpointQuestion question;
  final DateTime startedAt;
  final ScoreResult? result;

  bool get isSubmitted => result != null;

  @override
  List<Object?> get props => [question, startedAt, result];
}

final class CareerBreakpointController
    extends AsyncNotifier<CareerBreakpointState> {
  @override
  Future<CareerBreakpointState> build() => _newQuestion();

  Future<CareerBreakpointState> _newQuestion([MatchSeed? seed]) async {
    final question = await ref
        .read(careerBreakpointGeneratorProvider)
        .generate(seed ?? MatchSeed.generate());
    return CareerBreakpointState(question: question, startedAt: DateTime.now());
  }

  void submit(int guess) {
    final current = state.value;
    if (current == null || current.isSubmitted) return;
    final result = _scoringStrategy.score(
      answer: guess,
      expected: current.question.correctValue,
      elapsed: DateTime.now().difference(current.startedAt),
      timeLimit: careerBreakpointTimeLimit,
    );
    state = AsyncData(
      CareerBreakpointState(
        question: current.question,
        startedAt: current.startedAt,
        result: result,
      ),
    );
  }

  /// Called when the on-screen countdown ring reaches zero with no guess
  /// submitted — scores zero, the same "no answer" outcome
  /// `OneClubPlayersController.timeOut()` gives its own game. Previously
  /// this game's time limit only affected scoring after a submit; the
  /// visible countdown ring (spec: "oyun hissi artırma") now needs a real
  /// enforcement path, since an unenforced-but-visible countdown would be
  /// misleading UI.
  void timeOut() {
    final current = state.value;
    if (current == null || current.isSubmitted) return;
    state = AsyncData(
      CareerBreakpointState(
        question: current.question,
        startedAt: current.startedAt,
        result: ScoreResult(
          points: 0,
          maxPoints: _scoringStrategy.maxPoints,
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

final careerBreakpointControllerProvider =
    AsyncNotifierProvider<CareerBreakpointController, CareerBreakpointState>(
      CareerBreakpointController.new,
    );

import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:game_engine/game_engine.dart';

import '../../../../../app/providers/core_providers.dart';

const Duration careerBreakpointTimeLimit = Duration(seconds: 30);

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

  Future<CareerBreakpointState> _newQuestion() async {
    final question = await ref
        .read(careerBreakpointGeneratorProvider)
        .generate(MatchSeed.generate());
    return CareerBreakpointState(question: question, startedAt: DateTime.now());
  }

  void submit(int guess) {
    final current = state.value;
    if (current == null || current.isSubmitted) return;
    const strategy = ClosestEstimateScoringStrategy();
    final result = strategy.score(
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

  Future<void> nextQuestion() async {
    state = const AsyncLoading();
    state = await AsyncValue.guard(_newQuestion);
  }
}

final careerBreakpointControllerProvider =
    AsyncNotifierProvider<CareerBreakpointController, CareerBreakpointState>(
      CareerBreakpointController.new,
    );

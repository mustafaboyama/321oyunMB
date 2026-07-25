import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';

import '../../../../../app/providers/core_providers.dart';

const Duration transferDetectiveTimeLimit = Duration(seconds: 30);

final class TransferDetectiveState extends Equatable {
  const TransferDetectiveState({
    required this.question,
    required this.currentOrder,
    required this.startedAt,
    required this.teamsById,
    this.result,
  });

  final TransferDetectiveQuestion question;
  final List<String> currentOrder;
  final DateTime startedAt;
  final Map<String, FootballTeam> teamsById;
  final ScoreResult? result;

  bool get isSubmitted => result != null;

  TransferDetectiveState copyWith({
    List<String>? currentOrder,
    ScoreResult? result,
  }) => TransferDetectiveState(
    question: question,
    currentOrder: currentOrder ?? this.currentOrder,
    startedAt: startedAt,
    teamsById: teamsById,
    result: result ?? this.result,
  );

  @override
  List<Object?> get props => [question, currentOrder, startedAt, result];
}

final class TransferDetectiveController
    extends AsyncNotifier<TransferDetectiveState> {
  @override
  Future<TransferDetectiveState> build() => _newQuestion();

  Future<TransferDetectiveState> _newQuestion([MatchSeed? seed]) async {
    final footballData = ref.read(footballDataRepositoryProvider);
    final question = await ref
        .read(transferDetectiveGeneratorProvider)
        .generate(seed ?? MatchSeed.generate());
    final teams = await footballData.getTeams(const TeamQuery());
    return TransferDetectiveState(
      question: question,
      currentOrder: question.shuffledTeamIds,
      startedAt: DateTime.now(),
      teamsById: {for (final team in teams) team.internalId: team},
    );
  }

  /// Passed to `ReorderableListView.onReorderItem`, which — unlike the
  /// deprecated `onReorder` — already adjusts [newIndex] for the removed
  /// item at [oldIndex], so no manual decrement is needed here.
  void reorder(int oldIndex, int newIndex) {
    final current = state.value;
    if (current == null || current.isSubmitted) return;
    final order = List<String>.of(current.currentOrder);
    final item = order.removeAt(oldIndex);
    order.insert(newIndex, item);
    state = AsyncData(current.copyWith(currentOrder: order));
  }

  void submit() {
    final current = state.value;
    if (current == null || current.isSubmitted) return;
    const strategy = OrderingScoringStrategy();
    final result = strategy.score(
      answer: current.currentOrder,
      expected: current.question.correctTeamIdOrder,
      elapsed: DateTime.now().difference(current.startedAt),
      timeLimit: transferDetectiveTimeLimit,
    );
    state = AsyncData(current.copyWith(result: result));
  }

  Future<void> playAgain() async {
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

final transferDetectiveControllerProvider =
    AsyncNotifierProvider<TransferDetectiveController, TransferDetectiveState>(
      TransferDetectiveController.new,
    );

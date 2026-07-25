import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';

import '../../../../../app/providers/core_providers.dart';

const Duration teamIntersectionTimeLimit = Duration(seconds: 60);

const TeamIntersectionScoringStrategy _scoringStrategy =
    TeamIntersectionScoringStrategy();

final class TeamIntersectionState extends Equatable {
  const TeamIntersectionState({
    required this.question,
    required this.startedAt,
    this.result,
    this.matchCount,
    this.submittedPlayerName,
  });

  final TeamIntersectionQuestion question;
  final DateTime startedAt;
  final ScoreResult? result;

  /// How many of the 5 shown clubs the submitted player matched — `null`
  /// until a submission (or timeout) resolves the round.
  final int? matchCount;
  final String? submittedPlayerName;

  bool get isAnswered => result != null;

  @override
  List<Object?> get props => [
    question,
    startedAt,
    result,
    matchCount,
    submittedPlayerName,
  ];
}

final class TeamIntersectionController
    extends AsyncNotifier<TeamIntersectionState> {
  @override
  Future<TeamIntersectionState> build() => _newQuestion();

  Future<TeamIntersectionState> _newQuestion([MatchSeed? seed]) async {
    final question = await ref
        .read(teamIntersectionGeneratorProvider)
        .generate(seed ?? MatchSeed.generate());
    return TeamIntersectionState(question: question, startedAt: DateTime.now());
  }

  Future<void> submit(FootballPlayer selectedPlayer) async {
    final current = state.value;
    if (current == null || current.isAnswered) return;

    final career = await ref
        .read(footballDataRepositoryProvider)
        .getPlayerCareer(selectedPlayer.internalId);
    final shownTeamIds = current.question.teams
        .map((team) => team.internalId)
        .toSet();
    final matchCount = career
        .map((entry) => entry.teamId)
        .toSet()
        .intersection(shownTeamIds)
        .length;

    final result = _scoringStrategy.score(
      matchCount: matchCount,
      elapsed: DateTime.now().difference(current.startedAt),
      timeLimit: teamIntersectionTimeLimit,
    );

    state = AsyncData(
      TeamIntersectionState(
        question: current.question,
        startedAt: current.startedAt,
        result: result,
        matchCount: matchCount,
        submittedPlayerName: selectedPlayer.fullName,
      ),
    );
  }

  /// Called when the ring reaches zero with no submission — scores as a
  /// 0-match wrong answer, the same outcome an unrelated-name submission
  /// would give.
  void timeOut() {
    final current = state.value;
    if (current == null || current.isAnswered) return;
    state = AsyncData(
      TeamIntersectionState(
        question: current.question,
        startedAt: current.startedAt,
        result: ScoreResult(
          points: 0,
          maxPoints: _scoringStrategy.maxPoints,
          isCorrect: false,
        ),
        matchCount: 0,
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

final teamIntersectionControllerProvider =
    AsyncNotifierProvider<TeamIntersectionController, TeamIntersectionState>(
      TeamIntersectionController.new,
    );

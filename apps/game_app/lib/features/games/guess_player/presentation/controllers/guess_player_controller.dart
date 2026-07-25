import 'package:equatable/equatable.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:football_data/football_data.dart';
import 'package:game_engine/game_engine.dart';

import '../../../../../app/providers/core_providers.dart';

const int maxGuessPlayerClueCount = 5;

final class GuessPlayerState extends Equatable {
  const GuessPlayerState({
    required this.question,
    required this.startedAt,
    this.revealedClueCount = 1,
    this.result,
  });

  final GuessPlayerQuestion question;
  final DateTime startedAt;

  /// 1-5, how many clues are currently visible — always at least 1 (the
  /// first clue is free, matching the reference's own opening state).
  final int revealedClueCount;

  final ScoreResult? result;

  bool get isAnswered => result != null;
  bool get allCluesRevealed => revealedClueCount >= maxGuessPlayerClueCount;

  @override
  List<Object?> get props => [question, startedAt, revealedClueCount, result];
}

final class GuessPlayerController extends AsyncNotifier<GuessPlayerState> {
  @override
  Future<GuessPlayerState> build() => _newQuestion();

  Future<GuessPlayerState> _newQuestion([MatchSeed? seed]) async {
    final question = await ref
        .read(guessPlayerGeneratorProvider)
        .generate(seed ?? MatchSeed.generate());
    return GuessPlayerState(question: question, startedAt: DateTime.now());
  }

  /// "Yeni ipucu aç" — each additional clue costs points regardless of
  /// whether the next guess is right, matching the reference's "reveal
  /// cost" framing rather than a time penalty (this game is untimed).
  void revealNextClue() {
    final current = state.value;
    if (current == null || current.isAnswered || current.allCluesRevealed) {
      return;
    }
    state = AsyncData(
      GuessPlayerState(
        question: current.question,
        startedAt: current.startedAt,
        revealedClueCount: current.revealedClueCount + 1,
      ),
    );
  }

  void submit(FootballPlayer guess) {
    final current = state.value;
    if (current == null || current.isAnswered) return;
    final isCorrect = guess.internalId == current.question.player.internalId;
    final points = isCorrect
        ? _scoreForClueCount(current.revealedClueCount)
        : 0;
    state = AsyncData(
      GuessPlayerState(
        question: current.question,
        startedAt: current.startedAt,
        revealedClueCount: current.revealedClueCount,
        result: ScoreResult(
          points: points,
          maxPoints: 500,
          isCorrect: isCorrect,
        ),
      ),
    );
  }

  /// "Cevabı Göster" — giving up at the last clue scores like any other
  /// wrong/no answer.
  void giveUp() {
    final current = state.value;
    if (current == null || current.isAnswered) return;
    state = AsyncData(
      GuessPlayerState(
        question: current.question,
        startedAt: current.startedAt,
        revealedClueCount: current.revealedClueCount,
        result: const ScoreResult(points: 0, maxPoints: 500, isCorrect: false),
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

  int _scoreForClueCount(int clueCount) {
    final clamped = clueCount.clamp(1, maxGuessPlayerClueCount);
    return (600 - clamped * 100).clamp(100, 500);
  }
}

final guessPlayerControllerProvider =
    AsyncNotifierProvider<GuessPlayerController, GuessPlayerState>(
      GuessPlayerController.new,
    );

import 'package:flutter_test/flutter_test.dart';
import 'package:game_app/features/games/common/hot_seat_session.dart';
import 'package:game_engine/game_engine.dart';

const _resultA = ScoreResult(points: 100, maxPoints: 150, isCorrect: true);
const _resultB = ScoreResult(points: 50, maxPoints: 150, isCorrect: false);

void main() {
  group('HotSeatSession', () {
    test('starts on round 1, player one\'s turn, zero scores', () {
      final session = HotSeatSession.start();
      expect(session.currentRound, 1);
      expect(session.phase, HotSeatPhase.playerOneTurn);
      expect(session.scores, [0, 0]);
      expect(session.pendingFirstResult, isNull);
    });

    test(
      'player one answering moves to handoff without revealing the result',
      () {
        final session = HotSeatSession.start().afterFirstPlayerAnswer(_resultA);
        expect(session.phase, HotSeatPhase.handoff);
        expect(session.pendingFirstResult, _resultA);
        // Scores are not tallied until player two has also answered.
        expect(session.scores, [0, 0]);
      },
    );

    test(
      'dismissing the handoff starts player two\'s turn on the same seed',
      () {
        final start = HotSeatSession.start();
        final afterHandoff = start
            .afterFirstPlayerAnswer(_resultA)
            .beginSecondPlayerTurn();
        expect(afterHandoff.phase, HotSeatPhase.playerTwoTurn);
        expect(afterHandoff.roundSeed, start.roundSeed);
      },
    );

    test('player two answering tallies both scores and reveals the round', () {
      final session = HotSeatSession.start()
          .afterFirstPlayerAnswer(_resultA)
          .beginSecondPlayerTurn()
          .afterSecondPlayerAnswer(_resultB);
      expect(session.phase, HotSeatPhase.roundReveal);
      expect(session.scores, [100, 50]);
      expect(session.lastRoundResults, (_resultA, _resultB));
    });

    test(
      'continuing after a mid-match reveal starts a new round with a new seed',
      () {
        final start = HotSeatSession.start();
        final afterRound1 = start
            .afterFirstPlayerAnswer(_resultA)
            .beginSecondPlayerTurn()
            .afterSecondPlayerAnswer(_resultB)
            .continueAfterReveal();
        expect(afterRound1.currentRound, 2);
        expect(afterRound1.phase, HotSeatPhase.playerOneTurn);
        expect(afterRound1.pendingFirstResult, isNull);
        // Cumulative score carries over between rounds.
        expect(afterRound1.scores, [100, 50]);
        // A fresh seed — round 2 must not reuse round 1's question.
        expect(afterRound1.roundSeed, isNot(start.roundSeed));
      },
    );

    test('completes the match once totalRounds is reached, with a winner', () {
      var session = HotSeatSession.start(totalRounds: 2);
      for (var round = 0; round < 2; round++) {
        session = session
            .afterFirstPlayerAnswer(_resultA)
            .beginSecondPlayerTurn()
            .afterSecondPlayerAnswer(_resultB)
            .continueAfterReveal();
      }
      expect(session.isMatchComplete, isTrue);
      expect(session.scores, [200, 100]);
      expect(session.winningPlayer, 1);
    });

    test('a tied final score has no winner', () {
      var session = HotSeatSession.start(totalRounds: 1);
      session = session
          .afterFirstPlayerAnswer(_resultA)
          .beginSecondPlayerTurn()
          .afterSecondPlayerAnswer(_resultA)
          .continueAfterReveal();
      expect(session.isMatchComplete, isTrue);
      expect(session.winningPlayer, isNull);
    });

    test(
      'starting a new round clears the previous round\'s pendingFirstResult',
      () {
        final session = HotSeatSession.start(totalRounds: 2)
            .afterFirstPlayerAnswer(_resultA)
            .beginSecondPlayerTurn()
            .afterSecondPlayerAnswer(_resultB)
            .continueAfterReveal();
        expect(session.pendingFirstResult, isNull);
      },
    );
  });
}

import 'package:leaderboard_domain/leaderboard_domain.dart';
import 'package:test/test.dart';

void main() {
  group('SimpleEloRatingStrategy', () {
    const strategy = SimpleEloRatingStrategy();

    test('a win against an equally-rated opponent increases rating', () {
      final newRating = strategy.computeNewRating(
        currentRating: 1200,
        opponentRating: 1200,
        outcome: MatchOutcomeForRating.win,
      );
      expect(newRating, greaterThan(1200));
    });

    test('a loss against an equally-rated opponent decreases rating', () {
      final newRating = strategy.computeNewRating(
        currentRating: 1200,
        opponentRating: 1200,
        outcome: MatchOutcomeForRating.loss,
      );
      expect(newRating, lessThan(1200));
    });

    test(
      'a draw against an equally-rated opponent leaves rating unchanged',
      () {
        final newRating = strategy.computeNewRating(
          currentRating: 1200,
          opponentRating: 1200,
          outcome: MatchOutcomeForRating.draw,
        );
        expect(newRating, 1200);
      },
    );

    test(
      'beating a much higher-rated opponent earns more than beating an equal one',
      () {
        const equalOpponentGain = SimpleEloRatingStrategy();
        final vsEqual = equalOpponentGain.computeNewRating(
          currentRating: 1200,
          opponentRating: 1200,
          outcome: MatchOutcomeForRating.win,
        );
        final vsStronger = equalOpponentGain.computeNewRating(
          currentRating: 1200,
          opponentRating: 1600,
          outcome: MatchOutcomeForRating.win,
        );
        expect(vsStronger - 1200, greaterThan(vsEqual - 1200));
      },
    );
  });

  group('MockLeaderboardRepository', () {
    test('returns ranked entries', () async {
      final repository = MockLeaderboardRepository();
      final entries = await repository.getLeaderboard(
        const LeaderboardQuery(scope: LeaderboardScope.general),
      );
      expect(entries, isNotEmpty);
      for (var i = 1; i < entries.length; i++) {
        expect(entries[i].rank, greaterThan(entries[i - 1].rank));
      }
    });
  });
}

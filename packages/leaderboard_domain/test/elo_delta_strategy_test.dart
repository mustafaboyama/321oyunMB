import 'package:leaderboard_domain/leaderboard_domain.dart';
import 'package:test/test.dart';

void main() {
  group('RankedEloStrategy', () {
    const strategy = RankedEloStrategy(kFactor: 32);

    test('ratingType is ranked', () {
      expect(strategy.ratingType, RatingType.ranked);
    });

    test('a win against an equally-rated opponent yields a positive delta', () {
      final delta = strategy.computeDelta(
        playerRating: 1200,
        opponentRating: 1200,
        actualScore: 1.0,
        marginMultiplier: 1.0,
      );
      expect(delta, greaterThan(0));
      // expectedScore = 0.5, delta = 32 * (1 - 0.5) * 1.0 = 16.
      expect(delta, 16);
    });

    test(
      'a loss against an equally-rated opponent yields a negative delta',
      () {
        final delta = strategy.computeDelta(
          playerRating: 1200,
          opponentRating: 1200,
          actualScore: 0.0,
          marginMultiplier: 1.0,
        );
        expect(delta, lessThan(0));
        expect(delta, -16);
      },
    );

    test('a draw against an equally-rated opponent yields zero delta', () {
      final delta = strategy.computeDelta(
        playerRating: 1200,
        opponentRating: 1200,
        actualScore: 0.5,
        marginMultiplier: 1.0,
      );
      expect(delta, 0);
    });

    test('a bigger margin multiplier yields a bigger delta, bounded', () {
      final narrow = strategy.computeDelta(
        playerRating: 1200,
        opponentRating: 1200,
        actualScore: 1.0,
        marginMultiplier: 1.00,
      );
      final blowout = strategy.computeDelta(
        playerRating: 1200,
        opponentRating: 1200,
        actualScore: 1.0,
        marginMultiplier: 1.30,
      );
      expect(blowout, greaterThan(narrow));
      // Bounded: never more than the multiplier's own ceiling times the
      // base delta — no unlimited farming from margin alone.
      expect(blowout, lessThanOrEqualTo((narrow * 1.30).round()));
    });

    test(
      'beating a much higher-rated opponent earns more than beating an equal one',
      () {
        final vsEqual = strategy.computeDelta(
          playerRating: 1200,
          opponentRating: 1200,
          actualScore: 1.0,
          marginMultiplier: 1.0,
        );
        final vsStronger = strategy.computeDelta(
          playerRating: 1200,
          opponentRating: 1600,
          actualScore: 1.0,
          marginMultiplier: 1.0,
        );
        expect(vsStronger, greaterThan(vsEqual));
      },
    );
  });

  group('TournamentEloStrategy', () {
    test('ratingType is tournament, independent from ranked', () {
      const strategy = TournamentEloStrategy(kFactor: 32);
      expect(strategy.ratingType, RatingType.tournament);
    });

    test('a different kFactor than ranked produces a different delta', () {
      const highK = TournamentEloStrategy(kFactor: 64);
      const lowK = TournamentEloStrategy(kFactor: 16);
      final highDelta = highK.computeDelta(
        playerRating: 1200,
        opponentRating: 1200,
        actualScore: 1.0,
        marginMultiplier: 1.0,
      );
      final lowDelta = lowK.computeDelta(
        playerRating: 1200,
        opponentRating: 1200,
        actualScore: 1.0,
        marginMultiplier: 1.0,
      );
      expect(highDelta, greaterThan(lowDelta));
    });
  });

  group('UnrankedNoRatingStrategy', () {
    const strategy = UnrankedNoRatingStrategy();

    test('ratingType is null — it never touches any rating', () {
      expect(strategy.ratingType, isNull);
    });

    test('always returns a zero delta regardless of inputs', () {
      expect(
        strategy.computeDelta(
          playerRating: 800,
          opponentRating: 2000,
          actualScore: 1.0,
          marginMultiplier: 1.30,
        ),
        0,
      );
    });
  });

  group('EloConfig.marginMultiplierFor', () {
    const config = EloConfig();

    test('a narrow margin uses the base multiplier', () {
      expect(config.marginMultiplierFor(0.0), 1.00);
      expect(config.marginMultiplierFor(0.34), 1.00);
    });

    test('a moderate margin uses the middle multiplier', () {
      expect(config.marginMultiplierFor(0.35), 1.15);
      expect(config.marginMultiplierFor(0.67), 1.15);
    });

    test('a large margin uses the capped maximum multiplier', () {
      expect(config.marginMultiplierFor(0.68), 1.30);
      expect(config.marginMultiplierFor(1.0), 1.30);
    });
  });

  group('relativeMargin', () {
    test('a non-positive winner score is defined as zero margin', () {
      expect(relativeMargin(winnerScore: 0, loserScore: 0), 0);
    });

    test('computes the margin relative to the winner\'s score', () {
      // 3-0 equivalent: full margin.
      expect(relativeMargin(winnerScore: 100, loserScore: 0), 1.0);
      // A near-tie: small margin.
      expect(
        relativeMargin(winnerScore: 100, loserScore: 95),
        closeTo(0.05, 0.001),
      );
    });

    test('is always clamped to [0,1]', () {
      final margin = relativeMargin(winnerScore: 10, loserScore: -5);
      expect(margin, lessThanOrEqualTo(1.0));
      expect(margin, greaterThanOrEqualTo(0.0));
    });
  });
}

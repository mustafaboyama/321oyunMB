import 'package:leaderboard_domain/leaderboard_domain.dart';
import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  MockMatchSettlementRepository buildRepository({EloConfig? config}) =>
      MockMatchSettlementRepository(
        store: InMemoryKeyValueStore(),
        config: config ?? const EloConfig(),
      );

  group('getCurrentRating', () {
    test('a user with no history starts at the 1000 baseline', () async {
      final repository = buildRepository();
      expect(
        await repository.getCurrentRating(
          userId: 'u1',
          ratingType: RatingType.ranked,
        ),
        1000,
      );
    });
  });

  group('settleMatch — ranked', () {
    test('the winner gains Ranked Elo and the loser loses the same amount '
        '(symmetric zero-sum)', () async {
      final repository = buildRepository();
      final record = await repository.settleMatch(
        matchId: 'm1',
        gameId: 'transfer_detective',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 100,
        scoreB: 50,
      );

      expect(
        record.playerARatingAfter,
        greaterThan(record.playerARatingBefore),
      );
      expect(record.playerBRatingAfter, lessThan(record.playerBRatingBefore));
      final deltaA = record.playerARatingAfter - record.playerARatingBefore;
      final deltaB = record.playerBRatingAfter - record.playerBRatingBefore;
      expect(deltaA, -deltaB);

      expect(
        await repository.getCurrentRating(
          userId: 'a',
          ratingType: RatingType.ranked,
        ),
        record.playerARatingAfter,
      );
    });

    test('never affects Tournament Elo', () async {
      final repository = buildRepository();
      await repository.settleMatch(
        matchId: 'm1',
        gameId: 'transfer_detective',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 100,
        scoreB: 50,
      );

      expect(
        await repository.getCurrentRating(
          userId: 'a',
          ratingType: RatingType.tournament,
        ),
        1000,
      );
      expect(
        await repository.getCurrentRating(
          userId: 'b',
          ratingType: RatingType.tournament,
        ),
        1000,
      );
    });

    test('a bigger score margin yields a bigger Elo gain, bounded by the '
        'configured margin tiers', () async {
      final blowout = buildRepository();
      final blowoutRecord = await blowout.settleMatch(
        matchId: 'blowout',
        gameId: 'g',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 100,
        scoreB: 0,
      );

      final narrow = buildRepository();
      final narrowRecord = await narrow.settleMatch(
        matchId: 'narrow',
        gameId: 'g',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 100,
        scoreB: 95,
      );

      final blowoutGain =
          blowoutRecord.playerARatingAfter - blowoutRecord.playerARatingBefore;
      final narrowGain =
          narrowRecord.playerARatingAfter - narrowRecord.playerARatingBefore;
      expect(blowoutGain, greaterThan(narrowGain));
      expect(blowoutRecord.marginMultiplier, 1.30);
      expect(narrowRecord.marginMultiplier, 1.00);
    });

    test('a draw leaves both ratings close to unchanged', () async {
      final repository = buildRepository();
      final record = await repository.settleMatch(
        matchId: 'm1',
        gameId: 'g',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 50,
        scoreB: 50,
        isDraw: true,
      );

      expect(record.outcome, MatchRecordOutcome.draw);
      expect(record.playerARatingAfter, record.playerARatingBefore);
      expect(record.playerBRatingAfter, record.playerBRatingBefore);
    });
  });

  group('settleMatch — unranked', () {
    test('never changes either player\'s rating, but still records match '
        'stats', () async {
      final repository = buildRepository();
      final record = await repository.settleMatch(
        matchId: 'm1',
        gameId: 'g',
        mode: MatchMode.unranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 100,
        scoreB: 50,
      );

      expect(record.playerARatingAfter, record.playerARatingBefore);
      expect(record.playerBRatingAfter, record.playerBRatingBefore);
      expect(record.strategyType, 'UnrankedNoRatingStrategy');
      expect(
        await repository.getCurrentRating(
          userId: 'a',
          ratingType: RatingType.ranked,
        ),
        1000,
      );

      final history = await repository.getMatchRecordsForUser(userId: 'a');
      expect(history, hasLength(1));
    });
  });

  group('settleMatch — tournament', () {
    test('affects only Tournament Elo, never Ranked Elo', () async {
      final repository = buildRepository();
      await repository.settleMatch(
        matchId: 'm1',
        gameId: 'g',
        mode: MatchMode.tournament,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 100,
        scoreB: 50,
      );

      expect(
        await repository.getCurrentRating(
          userId: 'a',
          ratingType: RatingType.tournament,
        ),
        greaterThan(1000),
      );
      expect(
        await repository.getCurrentRating(
          userId: 'a',
          ratingType: RatingType.ranked,
        ),
        1000,
      );
    });
  });

  group('idempotency', () {
    test(
      'settling the same matchId twice does not double-apply the rating change',
      () async {
        final repository = buildRepository();
        final first = await repository.settleMatch(
          matchId: 'm1',
          gameId: 'g',
          mode: MatchMode.ranked,
          playerAId: 'a',
          playerBId: 'b',
          scoreA: 100,
          scoreB: 50,
        );
        final second = await repository.settleMatch(
          matchId: 'm1',
          gameId: 'g',
          mode: MatchMode.ranked,
          playerAId: 'a',
          playerBId: 'b',
          scoreA: 100,
          scoreB: 50,
        );

        expect(second, equals(first));
        expect(
          await repository.getCurrentRating(
            userId: 'a',
            ratingType: RatingType.ranked,
          ),
          first.playerARatingAfter,
        );
      },
    );

    test('resubmitting the same result with a different score still returns '
        'the original record, not a re-settled one', () async {
      final repository = buildRepository();
      final first = await repository.settleMatch(
        matchId: 'm1',
        gameId: 'g',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 100,
        scoreB: 50,
      );
      final retried = await repository.settleMatch(
        matchId: 'm1',
        gameId: 'g',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 999,
        scoreB: 0,
      );

      expect(retried.scoreA, first.scoreA);
    });
  });

  group('abandonMatch', () {
    test(
      'the non-abandoning player wins outright at a neutral multiplier',
      () async {
        final repository = buildRepository();
        final record = await repository.abandonMatch(
          matchId: 'm1',
          gameId: 'g',
          mode: MatchMode.ranked,
          playerAId: 'a',
          playerBId: 'b',
          abandonedByUserId: 'b',
        );

        expect(record.outcome, MatchRecordOutcome.abandoned);
        expect(record.marginMultiplier, 1.0);
        expect(
          record.playerARatingAfter,
          greaterThan(record.playerARatingBefore),
        );
        expect(record.playerBRatingAfter, lessThan(record.playerBRatingBefore));
      },
    );

    test('is idempotent', () async {
      final repository = buildRepository();
      final first = await repository.abandonMatch(
        matchId: 'm1',
        gameId: 'g',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        abandonedByUserId: 'b',
      );
      final second = await repository.abandonMatch(
        matchId: 'm1',
        gameId: 'g',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        abandonedByUserId: 'a',
      );

      expect(second, equals(first));
    });
  });

  group('cancelMatch', () {
    test(
      'no rating change for either player, but matchId is consumed',
      () async {
        final repository = buildRepository();
        final record = await repository.cancelMatch(
          matchId: 'm1',
          gameId: 'g',
          mode: MatchMode.ranked,
          playerAId: 'a',
          playerBId: 'b',
        );

        expect(record.outcome, MatchRecordOutcome.cancelled);
        expect(record.playerARatingAfter, record.playerARatingBefore);
        expect(record.playerBRatingAfter, record.playerBRatingBefore);

        final replay = await repository.settleMatch(
          matchId: 'm1',
          gameId: 'g',
          mode: MatchMode.ranked,
          playerAId: 'a',
          playerBId: 'b',
          scoreA: 100,
          scoreB: 0,
        );
        expect(
          replay.outcome,
          MatchRecordOutcome.cancelled,
          reason: 'matchId already consumed',
        );
      },
    );
  });

  group('getMatchRecordsForUser', () {
    test('filters by gameId when provided', () async {
      final repository = buildRepository();
      await repository.settleMatch(
        matchId: 'm1',
        gameId: 'transfer_detective',
        mode: MatchMode.unranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 10,
        scoreB: 5,
      );
      await repository.settleMatch(
        matchId: 'm2',
        gameId: 'missing_club',
        mode: MatchMode.unranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 20,
        scoreB: 5,
      );

      final all = await repository.getMatchRecordsForUser(userId: 'a');
      expect(all, hasLength(2));

      final filtered = await repository.getMatchRecordsForUser(
        userId: 'a',
        gameId: 'transfer_detective',
      );
      expect(filtered, hasLength(1));
      expect(filtered.single.matchId, 'm1');
    });
  });

  group('persistence', () {
    test('ratings and match records survive being reloaded from the same '
        'underlying store (simulates an app hot-restart)', () async {
      final store = InMemoryKeyValueStore();
      final first = MockMatchSettlementRepository(store: store);
      await first.settleMatch(
        matchId: 'm1',
        gameId: 'g',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 100,
        scoreB: 50,
      );

      final reloaded = MockMatchSettlementRepository(store: store);
      final rating = await reloaded.getCurrentRating(
        userId: 'a',
        ratingType: RatingType.ranked,
      );
      expect(rating, greaterThan(1000));

      final replay = await reloaded.settleMatch(
        matchId: 'm1',
        gameId: 'g',
        mode: MatchMode.ranked,
        playerAId: 'a',
        playerBId: 'b',
        scoreA: 100,
        scoreB: 50,
      );
      expect(
        replay.playerARatingAfter,
        rating,
        reason: 'idempotency survives reload too',
      );
    });
  });
}

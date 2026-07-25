import 'package:shared_models/shared_models.dart';
import 'package:store_domain/store_domain.dart';
import 'package:test/test.dart';

void main() {
  MockGoldMembershipRepository buildRepository() =>
      MockGoldMembershipRepository(store: InMemoryKeyValueStore());

  final baseTime = DateTime.utc(2026, 1, 1);

  test('a user with no activations is not active', () async {
    final repository = buildRepository();
    final status = await repository.getStatus('u1', now: baseTime);
    expect(status.isActive, isFalse);
    expect(status.expiresAt, isNull);
  });

  test('activateGold makes the user active until the given expiry', () async {
    final repository = buildRepository();
    final expiresAt = baseTime.add(const Duration(days: 30));

    await repository.activateGold(
      userId: 'u1',
      expiresAt: expiresAt,
      requestId: 'txn-1',
    );

    final status = await repository.getStatus(
      'u1',
      now: baseTime.add(const Duration(days: 1)),
    );
    expect(status.isActive, isTrue);
    expect(status.expiresAt, expiresAt);
  });

  test('isActive becomes false once now passes expiresAt', () async {
    final repository = buildRepository();
    final expiresAt = baseTime.add(const Duration(days: 30));
    await repository.activateGold(
      userId: 'u1',
      expiresAt: expiresAt,
      requestId: 'txn-1',
    );

    final status = await repository.getStatus(
      'u1',
      now: baseTime.add(const Duration(days: 31)),
    );

    expect(status.isActive, isFalse);
    expect(
      status.expiresAt,
      expiresAt,
      reason: 'the lapsed date is still remembered',
    );
  });

  test('is idempotent — a retried activation with the same requestId does not '
      'extend the expiry twice', () async {
    final repository = buildRepository();
    final expiresAt = baseTime.add(const Duration(days: 30));

    await repository.activateGold(
      userId: 'u1',
      expiresAt: expiresAt,
      requestId: 'txn-1',
    );
    final retried = await repository.activateGold(
      userId: 'u1',
      expiresAt: baseTime.add(
        const Duration(days: 999),
      ), // would extend if applied
      requestId: 'txn-1',
    );

    expect(
      retried.expiresAt,
      expiresAt,
      reason: 'the duplicate requestId was ignored',
    );
  });

  test(
    'a renewal (new requestId) extends coverage to the later date',
    () async {
      final repository = buildRepository();
      await repository.activateGold(
        userId: 'u1',
        expiresAt: baseTime.add(const Duration(days: 30)),
        requestId: 'txn-1',
      );
      final renewed = await repository.activateGold(
        userId: 'u1',
        expiresAt: baseTime.add(const Duration(days: 60)),
        requestId: 'txn-2',
      );

      expect(renewed.expiresAt, baseTime.add(const Duration(days: 60)));
    },
  );
}

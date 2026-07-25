import 'package:energy_domain/energy_domain.dart';
import 'package:test/test.dart';

void main() {
  final baseTime = DateTime.utc(2026, 1, 1, 12);

  EnergyState buildState({
    required int currentEnergy,
    int maxEnergy = 20,
    DateTime? lastEnergyUpdateAt,
    Duration regenerationInterval = const Duration(minutes: 30),
  }) => EnergyState(
    userId: 'u1',
    currentEnergy: currentEnergy,
    maxEnergy: maxEnergy,
    lastEnergyUpdateAt: lastEnergyUpdateAt ?? baseTime,
    nextEnergyAt: currentEnergy >= maxEnergy
        ? null
        : (lastEnergyUpdateAt ?? baseTime).add(regenerationInterval),
    membershipType: MembershipTier.standard,
    regenerationInterval: regenerationInterval,
  );

  group('resolveEnergyState', () {
    test('no time elapsed leaves the state unchanged', () {
      final state = buildState(currentEnergy: 18);
      expect(resolveEnergyState(state, baseTime), state);
    });

    test('less than one full interval grants nothing', () {
      final state = buildState(currentEnergy: 18);
      final resolved = resolveEnergyState(
        state,
        baseTime.add(const Duration(minutes: 29)),
      );
      expect(resolved.currentEnergy, 18);
    });

    test('sequential regeneration: spending 2 energy returns the first point '
        'at +30 minutes and the second at +60 minutes, not both at once '
        '(spec: "ilk enerji 30 dakika sonra, ikincisi 60 dakika sonra")', () {
      final spent = buildState(currentEnergy: 18); // max 20, spent 2

      final at29 = resolveEnergyState(
        spent,
        baseTime.add(const Duration(minutes: 29)),
      );
      expect(at29.currentEnergy, 18, reason: 'not yet 30 minutes');

      final at30 = resolveEnergyState(
        spent,
        baseTime.add(const Duration(minutes: 30)),
      );
      expect(at30.currentEnergy, 19, reason: 'first point back at 30 min');

      final at59 = resolveEnergyState(
        spent,
        baseTime.add(const Duration(minutes: 59)),
      );
      expect(
        at59.currentEnergy,
        19,
        reason: 'second point not yet due at 59 min',
      );

      final at60 = resolveEnergyState(
        spent,
        baseTime.add(const Duration(minutes: 60)),
      );
      expect(at60.currentEnergy, 20, reason: 'second point back at 60 min');
    });

    test('reading twice in a row (once at 20 min, again at 30 min) still '
        'yields exactly one point at 30 min — partial progress is not lost '
        'or double-counted across repeated reads', () {
      final spent = buildState(currentEnergy: 18);
      final at20 = resolveEnergyState(
        spent,
        baseTime.add(const Duration(minutes: 20)),
      );
      expect(at20.currentEnergy, 18);

      final at30 = resolveEnergyState(
        at20,
        baseTime.add(const Duration(minutes: 30)),
      );
      expect(at30.currentEnergy, 19);
    });

    test('regeneration never exceeds maxEnergy', () {
      final spent = buildState(currentEnergy: 18);
      final resolved = resolveEnergyState(
        spent,
        baseTime.add(const Duration(days: 10)),
      );
      expect(resolved.currentEnergy, 20);
      expect(resolved.nextEnergyAt, isNull);
    });

    test('already at max energy is returned unchanged and does no work', () {
      final full = buildState(currentEnergy: 20);
      final resolved = resolveEnergyState(
        full,
        baseTime.add(const Duration(days: 1)),
      );
      expect(resolved, full);
    });

    test(
      'a backward clock jump is a no-op, never grants energy retroactively',
      () {
        final spent = buildState(currentEnergy: 18);
        final resolved = resolveEnergyState(
          spent,
          baseTime.subtract(const Duration(minutes: 30)),
        );
        expect(resolved, spent);
      },
    );

    test('nextEnergyAt is set to the next whole interval boundary', () {
      final spent = buildState(currentEnergy: 18);
      final at30 = resolveEnergyState(
        spent,
        baseTime.add(const Duration(minutes: 30)),
      );
      expect(at30.nextEnergyAt, baseTime.add(const Duration(minutes: 60)));
    });
  });
}

import 'package:app_core/app_core.dart';
import 'package:test/test.dart';

void main() {
  group('MockRewardedAdAdapter', () {
    test('completes successfully after the simulated watch duration', () async {
      const adapter = MockRewardedAdAdapter(
        simulatedWatchDuration: Duration(milliseconds: 1),
      );
      final result = await adapter.showRewardedAd(placementId: 'energy_topup');

      expect(result.status, AdResultStatus.completed);
      expect(result.isCompleted, isTrue);
    });
  });

  group('UnavailableRewardedAdAdapter', () {
    test(
      'always reports notAvailable rather than fabricating a successful ad',
      () async {
        const adapter = UnavailableRewardedAdAdapter();
        final result = await adapter.showRewardedAd(
          placementId: 'energy_topup',
        );

        expect(result.status, AdResultStatus.notAvailable);
        expect(result.isCompleted, isFalse);
      },
    );
  });
}

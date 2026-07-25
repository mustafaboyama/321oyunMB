import 'ad_result.dart';
import 'rewarded_ad_adapter.dart';

/// DEVELOPMENT-ONLY [RewardedAdAdapter]. Simulates a rewarded ad that
/// always finishes successfully after [simulatedWatchDuration]. Never
/// wire this into a staging/production build — a fabricated
/// "always succeeds" ad must never ship (see
/// [UnavailableRewardedAdAdapter] for the safe default until a real ad
/// SDK/provider is chosen, tracked in `docs/unresolved-decisions.md`).
final class MockRewardedAdAdapter implements RewardedAdAdapter {
  const MockRewardedAdAdapter({
    this.simulatedWatchDuration = const Duration(seconds: 2),
  });

  final Duration simulatedWatchDuration;

  @override
  Future<AdResult> showRewardedAd({required String placementId}) async {
    await Future<void>.delayed(simulatedWatchDuration);
    return const AdResult(status: AdResultStatus.completed);
  }
}

import 'ad_result.dart';
import 'rewarded_ad_adapter.dart';

/// Safe default [RewardedAdAdapter] for every build until a real ad
/// SDK/provider is chosen (see `docs/unresolved-decisions.md`) — always
/// reports [AdResultStatus.notAvailable] rather than fabricating a
/// successful ad. Mirrors [NoOpAnalyticsAdapter]'s role for analytics: a
/// caller must treat "not available" the same as "not shown," never as
/// a completed ad.
final class UnavailableRewardedAdAdapter implements RewardedAdAdapter {
  const UnavailableRewardedAdAdapter();

  @override
  Future<AdResult> showRewardedAd({required String placementId}) async =>
      const AdResult(status: AdResultStatus.notAvailable);
}

import 'ad_result.dart';

/// Provider-agnostic rewarded-ad sink, mirroring [AnalyticsService]'s
/// role for analytics. No implementation here ever talks to a real ad
/// SDK — see [MockRewardedAdAdapter] (development-only) and
/// [UnavailableRewardedAdAdapter] (the safe default everywhere else). A
/// production adapter (AdMob, Unity Ads, ...) implements this same
/// interface in the consuming app, never in a domain package. A caller
/// must only grant a reward when the returned [AdResult.isCompleted] is
/// `true` — never on close/skip, and never assume any particular ad
/// duration (that is entirely provider-dependent).
abstract interface class RewardedAdAdapter {
  Future<AdResult> showRewardedAd({required String placementId});
}

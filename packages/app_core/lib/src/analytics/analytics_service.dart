import 'analytics_event.dart';

/// Provider-agnostic analytics sink. No implementation here ever talks to a
/// real analytics backend — see [DebugConsoleAnalyticsAdapter] and
/// [NoOpAnalyticsAdapter]. A production adapter (Firebase Analytics,
/// Amplitude, PostHog, ...) implements this same interface in the
/// consuming app, never in a domain package.
abstract interface class AnalyticsService {
  void track(AnalyticsEvent event);
}

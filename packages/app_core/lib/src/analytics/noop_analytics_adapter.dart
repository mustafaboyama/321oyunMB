import 'analytics_event.dart';
import 'analytics_service.dart';

/// [AnalyticsService] that discards every event. Used in widget tests and
/// as the default provider override so tests never depend on console
/// output.
final class NoOpAnalyticsAdapter implements AnalyticsService {
  const NoOpAnalyticsAdapter();

  @override
  void track(AnalyticsEvent event) {}
}

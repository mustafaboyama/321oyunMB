import 'analytics_event.dart';
import 'analytics_service.dart';

/// Development-only [AnalyticsService] that validates and prints events to
/// the console. Never wire this into a staging/production build.
final class DebugConsoleAnalyticsAdapter implements AnalyticsService {
  const DebugConsoleAnalyticsAdapter();

  @override
  void track(AnalyticsEvent event) {
    event.validate();
    // ignore: avoid_print
    print('[analytics] ${event.name.name} ${event.properties}');
  }
}

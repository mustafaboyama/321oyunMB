// Confirms the re-export in lib/analytics_domain.dart keeps resolving to
// app_core's real implementation (see README.md) — a break here would mean
// importing this package silently stops working.
import 'package:analytics_domain/analytics_domain.dart';
import 'package:test/test.dart';

void main() {
  test('re-exported types are usable through this package', () {
    final AnalyticsService service = NoOpAnalyticsAdapter();
    final event = AnalyticsEvent.appOpen();

    expect(event.name, AnalyticsEventName.appOpen);
    expect(() => service.track(event), returnsNormally);
    expect(forbiddenAnalyticsPropertyKeys, contains('password'));
    expect(() => assertNoForbiddenKeys('appOpen', const {}), returnsNormally);
    expect(
      () => assertNoForbiddenKeys('appOpen', const {'password': 'x'}),
      throwsStateError,
    );
  });
}

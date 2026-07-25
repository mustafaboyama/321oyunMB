/// See README.md: this package intentionally re-exports `app_core`'s
/// analytics types rather than defining its own. Import this package (or
/// `app_core` directly) — both resolve to the same implementation.
library;

export 'package:app_core/app_core.dart'
    show
        AnalyticsEvent,
        AnalyticsEventName,
        AnalyticsService,
        DebugConsoleAnalyticsAdapter,
        NoOpAnalyticsAdapter,
        assertNoForbiddenKeys,
        forbiddenAnalyticsPropertyKeys;

# analytics_domain

**This package intentionally has no implementation of its own.** The analytics abstraction
(`AnalyticsEvent`, `AnalyticsService`, `DebugConsoleAnalyticsAdapter`, `NoOpAnalyticsAdapter`) is
one of the items fully implemented in this build, and it lives in `packages/app_core` — analytics
is a cross-cutting infrastructure concern used by every feature, not an independent product
domain, so it was built alongside `EnvConfig` and the error mapper rather than duplicated here.

This package exists only so the repository's directory structure matches the one specified for
the workspace, and re-exports `app_core`'s analytics types so `import 'package:analytics_domain/analytics_domain.dart'`
works exactly like importing them from `app_core`. See `docs/architecture.md` for the full
rationale. Do not add a second, competing `AnalyticsService` implementation here.

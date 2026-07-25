import 'app_environment.dart';

/// Typed, validated runtime configuration. Populated by each app's
/// `lib/bootstrap/env_*.dart` from `--dart-define` values (see
/// `docs/architecture.md` §9) — never read from a `.env` file at runtime,
/// since release builds cannot access the filesystem for that.
///
/// No field here holds a real credential; every provider URL/key is a
/// placeholder until a backend/provider is selected
/// (see `docs/unresolved-decisions.md`).
final class EnvConfig {
  const EnvConfig({
    required this.environment,
    this.backendApiBaseUrl = '',
    this.footballDataApiBaseUrl = '',
    this.footballDataApiKey = '',
    this.googleOauthClientId = '',
    this.appleSignInServiceId = '',
    this.analyticsProvider = 'debug_console',
    this.errorTrackingDsn = '',
    this.pushNotificationSenderId = '',
    this.legalTermsUrl = '',
    this.legalPrivacyUrl = '',
    this.supportUrl = '',
    this.companyWebsiteUrl = '',
    this.gameWebsiteUrl = '',
    this.companyName = '',
    this.socialTwitterUrl = '',
    this.socialInstagramUrl = '',
    this.socialDiscordUrl = '',
    this.appStoreUrl = '',
    this.playStoreUrl = '',
  });

  final AppEnvironment environment;
  final String backendApiBaseUrl;
  final String footballDataApiBaseUrl;
  final String footballDataApiKey;
  final String googleOauthClientId;
  final String appleSignInServiceId;
  final String analyticsProvider;
  final String errorTrackingDsn;
  final String pushNotificationSenderId;
  final String legalTermsUrl;
  final String legalPrivacyUrl;
  final String supportUrl;
  final String companyWebsiteUrl;
  final String gameWebsiteUrl;

  /// Shown in the Profile footer — empty until a real company name is
  /// set via `--dart-define` (see `docs/unresolved-decisions.md`).
  final String companyName;

  /// Profile's social-links row hides any of these that are empty —
  /// spec: "Boş veya geçersiz bağlantıyı gösterme."
  final String socialTwitterUrl;
  final String socialInstagramUrl;
  final String socialDiscordUrl;

  /// Profile's "rate us" card is disabled/"Coming soon" until the
  /// relevant one of these is set (the app isn't published to either
  /// store yet).
  final String appStoreUrl;
  final String playStoreUrl;

  bool get isDevelopment => environment == AppEnvironment.development;

  /// Returns a human-readable list of problems with this configuration.
  /// Empty list means the configuration is valid for [environment].
  ///
  /// In development, missing provider URLs are expected (mock
  /// implementations are used instead) and are not reported as errors.
  /// In staging/production, a missing backend URL is a startup error —
  /// today that will always fail because no backend has been selected yet;
  /// that is intentional until a provider adapter exists.
  List<String> validate() {
    if (isDevelopment) return const [];

    final issues = <String>[];
    if (backendApiBaseUrl.isEmpty) {
      issues.add('backendApiBaseUrl is required outside development');
    }
    if (legalTermsUrl.isEmpty) {
      issues.add('legalTermsUrl is required outside development');
    }
    if (legalPrivacyUrl.isEmpty) {
      issues.add('legalPrivacyUrl is required outside development');
    }
    return issues;
  }
}

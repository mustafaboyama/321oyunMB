import 'package:app_core/app_core.dart';

/// Builds the app's [EnvConfig] from `--dart-define` values. Every
/// default is safe for local development; nothing here is a real
/// credential (see `.env.example` at the repo root and
/// `docs/architecture.md` §9).
EnvConfig buildEnvConfig() {
  const environmentName = String.fromEnvironment(
    'APP_ENV',
    defaultValue: 'development',
  );
  final config = EnvConfig(
    environment: AppEnvironment.fromName(environmentName),
    backendApiBaseUrl: const String.fromEnvironment('BACKEND_API_BASE_URL'),
    footballDataApiBaseUrl: const String.fromEnvironment(
      'FOOTBALL_DATA_API_BASE_URL',
    ),
    footballDataApiKey: const String.fromEnvironment('FOOTBALL_DATA_API_KEY'),
    googleOauthClientId: const String.fromEnvironment(
      'GOOGLE_OAUTH_CLIENT_ID_WEB',
    ),
    appleSignInServiceId: const String.fromEnvironment(
      'APPLE_SIGN_IN_SERVICE_ID',
    ),
    analyticsProvider: const String.fromEnvironment(
      'ANALYTICS_PROVIDER',
      defaultValue: 'debug_console',
    ),
    errorTrackingDsn: const String.fromEnvironment('ERROR_TRACKING_DSN'),
    pushNotificationSenderId: const String.fromEnvironment(
      'PUSH_NOTIFICATION_SENDER_ID',
    ),
    legalTermsUrl: const String.fromEnvironment(
      'LEGAL_TERMS_URL',
      defaultValue: 'https://example.com/terms',
    ),
    legalPrivacyUrl: const String.fromEnvironment(
      'LEGAL_PRIVACY_URL',
      defaultValue: 'https://example.com/privacy',
    ),
    supportUrl: const String.fromEnvironment(
      'SUPPORT_URL',
      defaultValue: 'https://example.com/support',
    ),
    companyWebsiteUrl: const String.fromEnvironment(
      'COMPANY_WEBSITE_URL',
      defaultValue: 'https://example.com',
    ),
    gameWebsiteUrl: const String.fromEnvironment(
      'GAME_WEBSITE_URL',
      defaultValue: 'https://example.com',
    ),
  );

  final issues = config.validate();
  if (issues.isNotEmpty) {
    throw StateError('Invalid environment configuration: ${issues.join(', ')}');
  }
  return config;
}

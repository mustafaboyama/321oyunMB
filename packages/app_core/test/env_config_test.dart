import 'package:app_core/app_core.dart';
import 'package:shared_models/shared_models.dart';
import 'package:test/test.dart';

void main() {
  group('EnvConfig.validate', () {
    test('development config has no required fields', () {
      const config = EnvConfig(environment: AppEnvironment.development);
      expect(config.validate(), isEmpty);
    });

    test('production config without a backend URL is invalid', () {
      const config = EnvConfig(environment: AppEnvironment.production);
      expect(config.validate(), isNotEmpty);
    });

    test('production config with required fields is valid', () {
      const config = EnvConfig(
        environment: AppEnvironment.production,
        backendApiBaseUrl: 'https://api.example.com',
        legalTermsUrl: 'https://example.com/terms',
        legalPrivacyUrl: 'https://example.com/privacy',
      );
      expect(config.validate(), isEmpty);
    });
  });

  group('FailureMessageMapper', () {
    test('never returns the raw failure message', () {
      const mapper = FailureMessageMapper();
      const failure = ServerFailure(message: 'stack trace leaked here');
      expect(mapper.messageKeyFor(failure), isNot(contains('leaked')));
      expect(mapper.messageKeyFor(failure), 'error.server');
    });

    test('maps ConfigurationFailure to error.configuration', () {
      const mapper = FailureMessageMapper();
      const failure = ConfigurationFailure(message: 'no client ID set');
      expect(mapper.messageKeyFor(failure), 'error.configuration');
    });
  });

  group('BiometricAuthenticator', () {
    test('UnsupportedBiometricAuthenticator always reports unsupported and '
        'never authenticates', () async {
      const authenticator = UnsupportedBiometricAuthenticator();
      expect(
        await authenticator.checkCapability(),
        BiometricCapability.unsupported,
      );
      expect(
        await authenticator.authenticate(reason: 'test'),
        BiometricAuthOutcome.error,
      );
    });
  });
}

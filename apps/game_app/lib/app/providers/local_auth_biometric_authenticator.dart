import 'package:app_core/app_core.dart';
import 'package:flutter/services.dart' show PlatformException;
import 'package:local_auth/local_auth.dart';

/// Real [BiometricAuthenticator] backed by the official `local_auth`
/// plugin (Face ID / Touch ID on iOS, BiometricPrompt on Android). This is
/// the only place `local_auth` is referenced — see
/// `docs/architecture.md` §4.
///
/// `local_auth` has no Windows/Linux/web platform implementation
/// registered, so every call here is wrapped defensively: on those
/// platforms (including this repo's Chrome-based dev/verification setup)
/// the plugin throws a `MissingPluginException` rather than returning a
/// normal "not supported" result, and that must never crash the app or
/// bubble up as a raw platform error — it is reported as
/// [BiometricCapability.unsupported] like any other unsupported device.
final class LocalAuthBiometricAuthenticator implements BiometricAuthenticator {
  LocalAuthBiometricAuthenticator({LocalAuthentication? localAuth})
    : _localAuth = localAuth ?? LocalAuthentication();

  final LocalAuthentication _localAuth;

  @override
  Future<BiometricCapability> checkCapability() async {
    try {
      final isSupported = await _localAuth.isDeviceSupported();
      final canCheckBiometrics = await _localAuth.canCheckBiometrics;
      if (!isSupported || !canCheckBiometrics) {
        return BiometricCapability.unsupported;
      }
      final available = await _localAuth.getAvailableBiometrics();
      return available.isEmpty
          ? BiometricCapability.notEnrolled
          : BiometricCapability.available;
    } catch (_) {
      // Includes `MissingPluginException` on platforms with no `local_auth`
      // implementation (web, Windows, Linux) — treated the same as "this
      // device has no biometric hardware", never surfaced as an error.
      return BiometricCapability.unsupported;
    }
  }

  @override
  Future<BiometricAuthOutcome> authenticate({required String reason}) async {
    try {
      final success = await _localAuth.authenticate(
        localizedReason: reason,
        options: const AuthenticationOptions(
          biometricOnly: true,
          stickyAuth: true,
        ),
      );
      return success
          ? BiometricAuthOutcome.success
          : BiometricAuthOutcome.cancelled;
    } on PlatformException catch (e) {
      const cancelCodes = {
        'UserCanceled',
        'SystemCancel',
        'auth_error.userCanceled',
        'auth_error.systemCancel',
      };
      return cancelCodes.contains(e.code)
          ? BiometricAuthOutcome.cancelled
          : BiometricAuthOutcome.error;
    } catch (_) {
      // Includes `MissingPluginException` on platforms with no `local_auth`
      // implementation — reported as a plain failure rather than crashing
      // the caller.
      return BiometricAuthOutcome.error;
    }
  }
}

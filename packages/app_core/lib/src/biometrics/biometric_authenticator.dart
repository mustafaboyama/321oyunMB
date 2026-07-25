/// Whether this device can offer biometric ("Face ID ile giriş yap" /
/// "Parmak izi ile giriş yap") sign-in at all right now.
enum BiometricCapability {
  /// The device/OS has no biometric hardware, or the app has no biometric
  /// plugin wired in (see [UnsupportedBiometricAuthenticator]).
  unsupported,

  /// Hardware exists but the user has not enrolled a fingerprint/face on
  /// the device itself (an OS-level setting outside this app's control).
  notEnrolled,

  /// Ready to prompt.
  available,
}

enum BiometricAuthOutcome { success, cancelled, failed, error }

/// Device-level biometric prompt, kept separate from [AuthRepository]:
/// this only asks "is this the device owner?" — it never sees a password
/// and never talks to a backend. `MockAuthRepository`/a real repository
/// decides what the prompt result is allowed to unlock (see
/// `AuthRepository.signInWithBiometrics`, which requires an existing
/// securely-stored session — biometric success alone proves identity, not
/// authorization).
abstract interface class BiometricAuthenticator {
  Future<BiometricCapability> checkCapability();

  /// Shows the OS biometric prompt. [reason] is the localized string shown
  /// to the user explaining why (required on iOS).
  Future<BiometricAuthOutcome> authenticate({required String reason});
}

/// Pure-Dart default: reports biometrics as unsupported and never prompts.
/// Used wherever no platform plugin is wired in (tests, and any consumer
/// that hasn't overridden the provider) so the rest of the app can depend
/// on [BiometricAuthenticator] without a hard Flutter-plugin dependency
/// leaking into `app_core`.
final class UnsupportedBiometricAuthenticator
    implements BiometricAuthenticator {
  const UnsupportedBiometricAuthenticator();

  @override
  Future<BiometricCapability> checkCapability() async =>
      BiometricCapability.unsupported;

  @override
  Future<BiometricAuthOutcome> authenticate({required String reason}) async =>
      BiometricAuthOutcome.error;
}

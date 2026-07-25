import '../entities/auth_result.dart';
import '../entities/auth_session.dart';
import '../entities/registration_profile.dart';

/// Authentication contract. The only implementation in this repository is
/// [MockAuthRepository] (development-only — see its doc comment). A real
/// backend adapter (e.g. `SupabaseAuthRepository`, `FirebaseAuthRepository`)
/// implements this same interface in the app layer; no domain or
/// presentation code should need to change when that happens.
abstract interface class AuthRepository {
  /// Emits the current session immediately on listen, then again whenever
  /// it changes (sign in, sign out, session expiry).
  Stream<AuthSession> observeSession();

  Future<AuthResult> registerWithEmail({
    required String email,
    required String password,
    required RegistrationProfile profile,
  });

  /// Live availability check for the registration form's username field
  /// (debounced by the caller). This is a convenience/UX check only — the
  /// authoritative check happens again inside [registerWithEmail] itself,
  /// since a username can be taken by another request between this call
  /// and submission.
  Future<bool> isUsernameAvailable(String username);

  /// [identifier] may be an email address or a username — resolving which
  /// one it is happens inside the repository/backend adapter.
  ///
  /// [rememberMe] controls where the resulting session is persisted, not
  /// just an in-memory preference: `true` stores it in the caller-supplied
  /// long-lived secure store (survives an app restart); `false` keeps it
  /// only in a short-lived, process-local store that is lost the moment
  /// the app is closed. Either way the session still carries an expiry —
  /// see `MockAuthRepository`'s doc comment for the exact durations.
  Future<AuthResult> signInWithIdentifier({
    required String identifier,
    required String password,
    bool rememberMe = false,
  });

  Future<AuthResult> signInWithGoogle();

  Future<AuthResult> signInWithApple();

  Future<AuthResult> continueAsGuest();

  Future<void> linkGoogleAccount();

  Future<void> linkAppleAccount();

  Future<void> resendVerificationEmail();

  Future<void> sendPasswordReset(String email);

  Future<void> signOut();

  Future<void> signOutAllDevices();

  /// `true` if a non-expired, securely-persisted "remember me" session
  /// exists on this device — independent of [observeSession]'s *current*
  /// value, since the current session can be `guest` or `unauthenticated`
  /// while a dormant remembered session still sits in secure storage
  /// (e.g. a guest who previously signed in with "remember me" and
  /// biometrics, then switched to guest browsing without signing out).
  /// The login screen uses this to decide whether to offer a biometric
  /// quick sign-in at all.
  Future<bool> hasRememberedSession();

  Future<bool> isBiometricLoginEnabled();

  /// Enables/disables the biometric quick sign-in shortcut. Enabling
  /// requires a currently-valid remembered session — see
  /// [hasRememberedSession] — since biometric login only ever unlocks an
  /// *already-issued* session, never a fresh credential check.
  Future<void> setBiometricLoginEnabled(bool enabled);

  /// Restores the securely-stored remembered session. Callers must have
  /// already confirmed the device owner's identity via a platform
  /// biometric prompt (see `BiometricAuthenticator` in `app_core`) before
  /// calling this — this method itself performs no biometric check; it
  /// only reads and validates the session that prompt is meant to unlock.
  /// Throws [AuthRepositoryException] if biometric login isn't enabled or
  /// no valid remembered session exists.
  Future<AuthResult> signInWithBiometrics();
}

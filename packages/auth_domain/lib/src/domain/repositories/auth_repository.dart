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

  /// [identifier] may be an email address or a username — resolving which
  /// one it is happens inside the repository/backend adapter.
  Future<AuthResult> signInWithIdentifier({
    required String identifier,
    required String password,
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
}

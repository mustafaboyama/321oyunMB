import 'package:auth_domain/auth_domain.dart';

/// Field-level validation errors as error-key strings (looked up against
/// ARB `validation*` keys by the screen — see
/// `docs/architecture.md` on why widgets never hardcode text). `null`
/// means the field is valid. Kept as a plain, widget-free function so it
/// is unit-testable without the Flutter test harness.
final class RegistrationFieldErrors {
  const RegistrationFieldErrors({
    this.email,
    this.password,
    this.passwordConfirmation,
    this.username,
    this.displayName,
    this.terms,
    this.privacy,
  });

  final String? email;
  final String? password;
  final String? passwordConfirmation;
  final String? username;
  final String? displayName;
  final String? terms;
  final String? privacy;

  bool get isValid =>
      email == null &&
      password == null &&
      passwordConfirmation == null &&
      username == null &&
      displayName == null &&
      terms == null &&
      privacy == null;

  /// Overrides individual fields, e.g. to fold a server-side conflict
  /// (username/email already taken) into the same error state client-side
  /// format validation uses. Each parameter is a getter — not the value
  /// itself — so passing `() => null` can distinguish "clear this field"
  /// from "leave it as-is" (omitted).
  RegistrationFieldErrors copyWith({
    String? Function()? email,
    String? Function()? password,
    String? Function()? passwordConfirmation,
    String? Function()? username,
    String? Function()? displayName,
    String? Function()? terms,
    String? Function()? privacy,
  }) {
    return RegistrationFieldErrors(
      email: email != null ? email() : this.email,
      password: password != null ? password() : this.password,
      passwordConfirmation: passwordConfirmation != null
          ? passwordConfirmation()
          : this.passwordConfirmation,
      username: username != null ? username() : this.username,
      displayName: displayName != null ? displayName() : this.displayName,
      terms: terms != null ? terms() : this.terms,
      privacy: privacy != null ? privacy() : this.privacy,
    );
  }
}

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

/// Format/presence validation only — username and email *uniqueness* is a
/// data-layer concern (a repository lookup) and is checked separately, both
/// live (debounced, spec: username availability check) and authoritatively
/// at submit time by `AuthRepository.registerWithEmail`.
///
/// Marketing consent has no validation rule: it's optional (spec: "Pazarlama
/// izni zorunlu olmamalı" — marketing consent must not be mandatory), so a
/// `null`/unset choice is always valid.
RegistrationFieldErrors validateRegistrationForm({
  required String email,
  required String password,
  required String passwordConfirmation,
  required String username,
  required String displayName,
  required bool acceptedTermsOfService,
  required bool acknowledgedPrivacyPolicy,
  required UsernameValidator usernameValidator,
}) {
  final usernameFormatError = usernameValidator.validate(username);

  return RegistrationFieldErrors(
    email: _emailPattern.hasMatch(email.trim()) ? null : 'invalid',
    password: password.length >= 8 ? null : 'tooShort',
    passwordConfirmation: password == passwordConfirmation ? null : 'mismatch',
    username: usernameFormatError?.name,
    displayName: displayName.trim().isEmpty ? 'required' : null,
    terms: acceptedTermsOfService ? null : 'required',
    privacy: acknowledgedPrivacyPolicy ? null : 'required',
  );
}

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
    this.dateOfBirth,
    this.terms,
    this.privacy,
    this.marketing,
  });

  final String? email;
  final String? password;
  final String? passwordConfirmation;
  final String? username;
  final String? displayName;
  final String? dateOfBirth;
  final String? terms;
  final String? privacy;
  final String? marketing;

  bool get isValid =>
      email == null &&
      password == null &&
      passwordConfirmation == null &&
      username == null &&
      displayName == null &&
      dateOfBirth == null &&
      terms == null &&
      privacy == null &&
      marketing == null;
}

final RegExp _emailPattern = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$');

RegistrationFieldErrors validateRegistrationForm({
  required String email,
  required String password,
  required String passwordConfirmation,
  required String username,
  required String displayName,
  required DateTime? dateOfBirth,
  required bool acceptedTermsOfService,
  required bool acknowledgedPrivacyPolicy,
  required MarketingConsent? marketingConsent,
  required UsernameValidator usernameValidator,
  required AgePolicy agePolicy,
  required DateTime now,
}) {
  final usernameFormatError = usernameValidator.validate(username);
  DateTime? effectiveDob = dateOfBirth;

  return RegistrationFieldErrors(
    email: _emailPattern.hasMatch(email.trim()) ? null : 'invalid',
    password: password.length >= 8 ? null : 'tooShort',
    passwordConfirmation: password == passwordConfirmation ? null : 'mismatch',
    username: usernameFormatError?.name,
    displayName: displayName.trim().isEmpty ? 'required' : null,
    dateOfBirth: effectiveDob == null
        ? 'required'
        : (agePolicy.isPlausibleDateOfBirth(effectiveDob, now: now)
              ? null
              : 'invalid'),
    terms: acceptedTermsOfService ? null : 'required',
    privacy: acknowledgedPrivacyPolicy ? null : 'required',
    marketing: marketingConsent == null ? 'required' : null,
  );
}

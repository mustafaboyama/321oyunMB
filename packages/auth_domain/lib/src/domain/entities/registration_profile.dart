import 'package:equatable/equatable.dart';
import 'package:shared_models/shared_models.dart';

import 'marketing_consent.dart';

/// Current legal content revision — bump this whenever the placeholder (or
/// eventual real) Terms of Service / Privacy Policy content changes, so
/// `RegistrationProfile.consentVersion` records exactly which version a
/// user agreed to.
const String kCurrentLegalConsentVersion = '1.0';

/// All fields required to register with email (spec §10). Favorite team and
/// interests are deliberately not present here — they are collected in a
/// separate optional onboarding step after account creation.
///
/// [dateOfBirth] is optional: registration no longer collects it (no
/// minimum-age policy has been decided — see `AgePolicy`'s doc comment),
/// but the field stays available for a future profile-completion step or
/// age-gated feature to populate without a data-model migration.
final class RegistrationProfile extends Equatable {
  const RegistrationProfile({
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    required this.username,
    required this.displayName,
    required this.countryCode,
    required this.acceptedTermsOfService,
    required this.acknowledgedPrivacyPolicy,
    required this.marketingConsent,
    this.dateOfBirth,
    this.consentVersion = kCurrentLegalConsentVersion,
    this.acceptedAt,
  });

  final String email;
  final String password;
  final String passwordConfirmation;
  final String username;
  final String displayName;
  final DateTime? dateOfBirth;
  final CountryCode countryCode;
  final bool acceptedTermsOfService;
  final bool acknowledgedPrivacyPolicy;
  final MarketingConsent marketingConsent;

  /// Which revision of the Terms of Service / Privacy Policy [email]
  /// agreed to (spec: "consider a data model that can record the consent
  /// version and acceptance date").
  final String consentVersion;

  /// When the user checked the mandatory consent boxes and submitted the
  /// form. `null` only for profiles built outside the real registration
  /// flow (e.g. test fixtures).
  final DateTime? acceptedAt;

  @override
  List<Object?> get props => [
    email,
    password,
    passwordConfirmation,
    username,
    displayName,
    dateOfBirth,
    countryCode,
    acceptedTermsOfService,
    acknowledgedPrivacyPolicy,
    marketingConsent,
    consentVersion,
    acceptedAt,
  ];
}

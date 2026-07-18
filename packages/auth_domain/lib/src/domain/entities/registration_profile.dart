import 'package:equatable/equatable.dart';
import 'package:shared_models/shared_models.dart';

import 'marketing_consent.dart';

/// All fields required to register with email (spec §10). Favorite team and
/// interests are deliberately not present here — they are collected in a
/// separate optional onboarding step after account creation.
final class RegistrationProfile extends Equatable {
  const RegistrationProfile({
    required this.email,
    required this.password,
    required this.passwordConfirmation,
    required this.username,
    required this.displayName,
    required this.dateOfBirth,
    required this.countryCode,
    required this.acceptedTermsOfService,
    required this.acknowledgedPrivacyPolicy,
    required this.marketingConsent,
  });

  final String email;
  final String password;
  final String passwordConfirmation;
  final String username;
  final String displayName;
  final DateTime dateOfBirth;
  final CountryCode countryCode;
  final bool acceptedTermsOfService;
  final bool acknowledgedPrivacyPolicy;
  final MarketingConsent marketingConsent;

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
  ];
}

import 'package:equatable/equatable.dart';
import 'package:shared_models/shared_models.dart';

import 'marketing_consent.dart';

/// An authenticated user's identity as known by the auth system. Profile
/// statistics (match history, ratings, badges, ...) live in
/// `profile_domain`'s `Profile` entity, not here — this entity only holds
/// what authentication itself owns.
///
/// [dateOfBirth] is optional (registration no longer collects it — see
/// `RegistrationProfile`'s doc comment) but stays part of this entity so a
/// future profile-completion step or age-gated feature can populate it
/// without a data-model migration. Must never be rendered in any UI; only
/// derived, non-identifying data (e.g. an age range) may ever be
/// displayed.
final class AuthUser extends Equatable {
  const AuthUser({
    required this.internalId,
    required this.playerId,
    required this.username,
    required this.displayName,
    required this.email,
    required this.emailVerified,
    required this.countryCode,
    required this.preferredLocale,
    required this.marketingConsent,
    required this.createdAt,
    this.dateOfBirth,
    this.consentVersion,
    this.acceptedAt,
    this.isTestAccount = false,
  });

  final InternalId internalId;
  final PlayerId playerId;

  /// Stored normalized (lowercase); UI displays it with a leading `@`.
  final String username;
  final String displayName;
  final String email;
  final bool emailVerified;
  final DateTime? dateOfBirth;
  final CountryCode countryCode;
  final LocaleTag preferredLocale;
  final MarketingConsent marketingConsent;
  final DateTime createdAt;

  /// Which revision of the Terms of Service / Privacy Policy this user
  /// agreed to at registration, and when — `null` for accounts created
  /// before this was tracked (social sign-in, old test fixtures).
  final String? consentVersion;
  final DateTime? acceptedAt;

  /// `true` only for the four local dev seed accounts (spec §33). Must be
  /// excluded from production analytics/leaderboards by every consumer
  /// that checks it.
  final bool isTestAccount;

  AuthUser copyWith({
    String? displayName,
    bool? emailVerified,
    CountryCode? countryCode,
    LocaleTag? preferredLocale,
  }) => AuthUser(
    internalId: internalId,
    playerId: playerId,
    username: username,
    displayName: displayName ?? this.displayName,
    email: email,
    emailVerified: emailVerified ?? this.emailVerified,
    dateOfBirth: dateOfBirth,
    countryCode: countryCode ?? this.countryCode,
    preferredLocale: preferredLocale ?? this.preferredLocale,
    marketingConsent: marketingConsent,
    createdAt: createdAt,
    consentVersion: consentVersion,
    acceptedAt: acceptedAt,
    isTestAccount: isTestAccount,
  );

  @override
  List<Object?> get props => [
    internalId,
    playerId,
    username,
    displayName,
    email,
    emailVerified,
    dateOfBirth,
    countryCode,
    preferredLocale,
    marketingConsent,
    createdAt,
    consentVersion,
    acceptedAt,
    isTestAccount,
  ];
}

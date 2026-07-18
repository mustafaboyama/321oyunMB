import 'package:equatable/equatable.dart';
import 'package:shared_models/shared_models.dart';

import 'marketing_consent.dart';

/// An authenticated user's identity as known by the auth system. Profile
/// statistics (match history, ratings, badges, ...) live in
/// `profile_domain`'s `Profile` entity, not here — this entity only holds
/// what authentication itself owns.
///
/// [dateOfBirth] is intentionally part of this entity (needed for the age
/// policy — see `docs/unresolved-decisions.md`) but must never be rendered
/// in any UI; only derived, non-identifying data (e.g. an age range) may
/// ever be displayed.
final class AuthUser extends Equatable {
  const AuthUser({
    required this.internalId,
    required this.playerId,
    required this.username,
    required this.displayName,
    required this.email,
    required this.emailVerified,
    required this.dateOfBirth,
    required this.countryCode,
    required this.preferredLocale,
    required this.marketingConsent,
    required this.createdAt,
    this.isTestAccount = false,
  });

  final InternalId internalId;
  final PlayerId playerId;

  /// Stored normalized (lowercase); UI displays it with a leading `@`.
  final String username;
  final String displayName;
  final String email;
  final bool emailVerified;
  final DateTime dateOfBirth;
  final CountryCode countryCode;
  final LocaleTag preferredLocale;
  final MarketingConsent marketingConsent;
  final DateTime createdAt;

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
    isTestAccount,
  ];
}

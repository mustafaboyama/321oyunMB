import 'package:shared_models/shared_models.dart';

import '../domain/entities/auth_user.dart';
import '../domain/entities/marketing_consent.dart';

/// JSON mapper used only by [MockAuthRepository] to persist the signed-in
/// user's fields to a [KeyValueStore] between app restarts. Not a general
/// serialization contract for [AuthUser] — a real backend adapter would
/// receive user data over its own wire format instead.
Map<String, dynamic> authUserToJson(AuthUser user) => {
  'internalId': user.internalId.value,
  'playerId': user.playerId.value,
  'username': user.username,
  'displayName': user.displayName,
  'email': user.email,
  'emailVerified': user.emailVerified,
  'dateOfBirth': user.dateOfBirth?.toIso8601String(),
  'countryCode': user.countryCode.value,
  'preferredLocale': user.preferredLocale.value,
  'marketingConsent': user.marketingConsent.name,
  'createdAt': user.createdAt.toIso8601String(),
  'consentVersion': user.consentVersion,
  'acceptedAt': user.acceptedAt?.toIso8601String(),
  'isTestAccount': user.isTestAccount,
};

AuthUser authUserFromJson(Map<String, dynamic> json) => AuthUser(
  internalId: InternalId(json['internalId'] as String),
  playerId: PlayerId(json['playerId'] as String),
  username: json['username'] as String,
  displayName: json['displayName'] as String,
  email: json['email'] as String,
  emailVerified: json['emailVerified'] as bool,
  dateOfBirth: (json['dateOfBirth'] as String?) == null
      ? null
      : DateTime.parse(json['dateOfBirth'] as String),
  countryCode: CountryCode(json['countryCode'] as String),
  preferredLocale: LocaleTag(json['preferredLocale'] as String),
  marketingConsent: MarketingConsent.values.byName(
    json['marketingConsent'] as String,
  ),
  createdAt: DateTime.parse(json['createdAt'] as String),
  consentVersion: json['consentVersion'] as String?,
  acceptedAt: (json['acceptedAt'] as String?) == null
      ? null
      : DateTime.parse(json['acceptedAt'] as String),
  isTestAccount: json['isTestAccount'] as bool? ?? false,
);

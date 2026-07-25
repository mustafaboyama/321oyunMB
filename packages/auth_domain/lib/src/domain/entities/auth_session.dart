import 'package:equatable/equatable.dart';

import 'auth_user.dart';

/// Sealed session state broadcast by `AuthRepository.observeSession()`. UI
/// always switches on the type — there is no nullable "current user"
/// getter, so a guest screen and an authenticated screen can never
/// accidentally share state.
sealed class AuthSession extends Equatable {
  const AuthSession();

  const factory AuthSession.guest() = GuestSession;

  const factory AuthSession.authenticated({
    required AuthUser user,
    required bool requiresProfileCompletion,
  }) = AuthenticatedSession;

  const factory AuthSession.unauthenticated() = UnauthenticatedSession;
}

/// Browsing without an account. See spec §7 for exactly which actions a
/// guest may and may not perform.
final class GuestSession extends AuthSession {
  const GuestSession();

  @override
  List<Object?> get props => const [];
}

final class AuthenticatedSession extends AuthSession {
  const AuthenticatedSession({
    required this.user,
    required this.requiresProfileCompletion,
  });

  final AuthUser user;

  /// `true` right after a social sign-in whose profile is missing
  /// required fields (username, date of birth, country) — spec §10:
  /// "Social sign-in users must complete any missing profile information
  /// after authentication."
  final bool requiresProfileCompletion;

  @override
  List<Object?> get props => [user, requiresProfileCompletion];
}

/// No session at all — the pre-Welcome-screen / signed-out state.
final class UnauthenticatedSession extends AuthSession {
  const UnauthenticatedSession();

  @override
  List<Object?> get props => const [];
}

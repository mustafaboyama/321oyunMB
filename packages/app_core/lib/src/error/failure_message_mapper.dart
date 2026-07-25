import 'package:shared_models/shared_models.dart';

/// Maps a [Failure] to a localization message key (looked up by the app in
/// its ARB files) rather than a raw string, so `app_core` never needs a
/// Flutter/localization dependency and every user-visible error message
/// stays translatable. Never returns [Failure.message] or [Failure.cause]
/// verbatim — those may contain technical detail unsafe to show a user.
final class FailureMessageMapper {
  const FailureMessageMapper();

  String messageKeyFor(Failure failure) => switch (failure) {
    NetworkFailure() => 'error.network',
    OfflineFailure() => 'error.offline',
    AuthFailure() => 'error.auth',
    ValidationFailure() => 'error.validation',
    AuthorizationFailure() => 'error.authorization',
    NotFoundFailure() => 'error.notFound',
    ConflictFailure(field: 'username') => 'error.usernameTaken',
    ConflictFailure(field: 'email') => 'error.emailTaken',
    ConflictFailure() => 'error.conflict',
    RateLimitFailure() => 'error.rateLimit',
    ServerFailure() => 'error.server',
    ConfigurationFailure() => 'error.configuration',
    UnknownFailure() => 'error.unknown',
  };
}

import 'package:equatable/equatable.dart';

/// Shared failure taxonomy used across every repository interface in the
/// workspace. UI layers map a [Failure] to a localized message via an
/// error-mapper (see `app_core`'s `FailureMessageMapper`) instead of
/// rendering [message] directly, so raw/technical text never reaches users.
sealed class Failure extends Equatable {
  const Failure({required this.message, this.cause});

  /// Technical description for logs/debugging. Never shown directly to
  /// end users and must never contain secrets, tokens, or passwords.
  final String message;

  /// Optional underlying exception/error that produced this failure.
  final Object? cause;

  @override
  List<Object?> get props => [runtimeType, message];
}

final class NetworkFailure extends Failure {
  const NetworkFailure({super.message = 'Network request failed', super.cause});
}

final class OfflineFailure extends Failure {
  const OfflineFailure({super.message = 'Device is offline', super.cause});
}

final class AuthFailure extends Failure {
  const AuthFailure({required super.message, super.cause});
}

final class ValidationFailure extends Failure {
  const ValidationFailure({
    required super.message,
    this.fieldErrors = const {},
    super.cause,
  });

  /// Field name -> error message-key, for form-level validation display.
  final Map<String, String> fieldErrors;

  @override
  List<Object?> get props => [runtimeType, message, fieldErrors];
}

final class AuthorizationFailure extends Failure {
  const AuthorizationFailure({super.message = 'Not authorized', super.cause});
}

final class NotFoundFailure extends Failure {
  const NotFoundFailure({super.message = 'Not found', super.cause});
}

final class ConflictFailure extends Failure {
  const ConflictFailure({super.message = 'Conflict', this.field, super.cause});

  /// Which field the conflict is about (e.g. `'username'`, `'email'`), so
  /// a form can show the error inline on that field instead of only a
  /// generic banner. `null` for conflicts with no single owning field.
  final String? field;

  @override
  List<Object?> get props => [runtimeType, message, field];
}

final class RateLimitFailure extends Failure {
  const RateLimitFailure({
    super.message = 'Rate limit exceeded',
    this.retryAfter,
    super.cause,
  });

  final Duration? retryAfter;

  @override
  List<Object?> get props => [runtimeType, message, retryAfter];
}

final class ServerFailure extends Failure {
  const ServerFailure({super.message = 'Server error', super.cause});
}

final class UnknownFailure extends Failure {
  const UnknownFailure({super.message = 'Unknown error', super.cause});
}

/// A capability exists in code but is missing the runtime configuration it
/// needs to actually work (e.g. a social sign-in provider with no client
/// ID set for this build). Distinct from [ServerFailure]/[NetworkFailure]
/// because the fix is a deployment/config change, not a retry.
final class ConfigurationFailure extends Failure {
  const ConfigurationFailure({required super.message, super.cause});
}

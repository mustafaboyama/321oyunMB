import 'package:shared_models/shared_models.dart';

/// Thrown by any `AuthRepository` implementation when an operation fails.
/// Carries a [Failure] so callers (Riverpod controllers) can map it to a
/// localized message via `app_core`'s `FailureMessageMapper` without ever
/// inspecting a provider-specific exception type.
final class AuthRepositoryException implements Exception {
  const AuthRepositoryException(this.failure);

  final Failure failure;

  @override
  String toString() => 'AuthRepositoryException(${failure.message})';
}

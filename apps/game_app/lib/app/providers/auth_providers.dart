import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core_providers.dart';

/// The single source of truth for "who is the current user" across the
/// entire app — every screen that needs to know guest/authenticated
/// status watches this instead of calling the repository directly.
final authSessionProvider = StreamProvider<AuthSession>((ref) {
  return ref.watch(authRepositoryProvider).observeSession();
});

/// `true` once the initial session has been read from storage. Used by
/// the splash screen / router redirect to avoid flashing the welcome
/// screen before a persisted session has loaded.
final isSessionReadyProvider = Provider<bool>((ref) {
  return ref.watch(authSessionProvider).hasValue;
});

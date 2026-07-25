import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:profile_domain/profile_domain.dart';

import 'auth_providers.dart';
import 'core_providers.dart';

/// `null` for a guest/unauthenticated session. For an authenticated
/// session, ensures a profile exists (creating one with deterministic
/// mock stats on first access) and returns it.
final profileProvider = FutureProvider<Profile?>((ref) async {
  final session = ref.watch(authSessionProvider).value;
  if (session is! AuthenticatedSession) return null;

  final user = session.user;
  return ref
      .watch(profileRepositoryProvider)
      .ensureProfile(
        userId: user.internalId,
        playerId: user.playerId,
        username: user.username,
        displayName: user.displayName,
        countryCode: user.countryCode,
        preferredLocale: user.preferredLocale,
        createdAt: user.createdAt,
      );
});

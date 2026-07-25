import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:store_domain/store_domain.dart';

import 'auth_providers.dart';
import 'core_providers.dart';

/// `null` for a guest/unauthenticated session — mirrors `profileProvider`'s
/// shape. The energy cap is kept in sync with this status by
/// `energyStateProvider`, not here — this provider only reports the
/// resolved membership itself.
final goldMembershipStatusProvider = FutureProvider<GoldMembershipState?>((
  ref,
) async {
  final session = ref.watch(authSessionProvider).value;
  if (session is! AuthenticatedSession) return null;

  final userId = session.user.internalId.value;
  return ref.watch(goldMembershipRepositoryProvider).getStatus(userId);
});

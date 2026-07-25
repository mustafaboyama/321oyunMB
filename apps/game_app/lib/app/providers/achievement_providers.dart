import 'package:achievement_domain/achievement_domain.dart';
import 'package:auth_domain/auth_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'auth_providers.dart';
import 'core_providers.dart';

/// The full badge catalog — same for every session, guest or not.
final allBadgesProvider = FutureProvider<List<Badge>>(
  (ref) => ref.watch(achievementRepositoryProvider).getAllBadges(),
);

/// `[]` for a guest/unauthenticated session — mirrors `profileProvider`'s
/// shape.
final badgeAwardsProvider = FutureProvider<List<BadgeAward>>((ref) async {
  final session = ref.watch(authSessionProvider).value;
  if (session is! AuthenticatedSession) return const [];
  return ref
      .watch(achievementRepositoryProvider)
      .getBadgeAwards(session.user.internalId.value);
});

/// Always exactly 6 entries (`null` = empty slot) — `null`-filled for a
/// guest/unauthenticated session, mirroring `profileProvider`'s shape.
final badgeShowcaseProvider = FutureProvider<List<String?>>((ref) async {
  final session = ref.watch(authSessionProvider).value;
  if (session is! AuthenticatedSession) {
    return const [null, null, null, null, null, null];
  }
  return ref
      .watch(achievementRepositoryProvider)
      .getBadgeShowcase(session.user.internalId.value);
});

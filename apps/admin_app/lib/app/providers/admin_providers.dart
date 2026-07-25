import 'package:daily_game_domain/daily_game_domain.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moderation_domain/moderation_domain.dart';
import 'package:shared_models/shared_models.dart';

/// A signed-in admin operator. There is no real backend behind this app —
/// see the doc comment on [AdminAuthController].
final class AdminUser {
  const AdminUser({required this.username, required this.role});

  final String username;
  final AdminRole role;
}

sealed class AdminSession {
  const AdminSession();
}

final class AdminSignedOut extends AdminSession {
  const AdminSignedOut();
}

final class AdminSignedIn extends AdminSession {
  const AdminSignedIn(this.user);

  final AdminUser user;
}

/// DEVELOPMENT-ONLY mock admin auth: any username signs in successfully,
/// with a role chosen from a dropdown (no password check, no backend). A
/// production admin panel must authenticate and authorize every request
/// server-side — see `docs/security.md` and `moderation_domain`'s
/// `AdminPermissions` doc comment.
final class AdminAuthController extends Notifier<AdminSession> {
  @override
  AdminSession build() => const AdminSignedOut();

  void signIn({required String username, required AdminRole role}) {
    state = AdminSignedIn(AdminUser(username: username, role: role));
  }

  void signOut() => state = const AdminSignedOut();
}

final adminAuthControllerProvider =
    NotifierProvider<AdminAuthController, AdminSession>(
      AdminAuthController.new,
    );

final moderationRepositoryProvider = Provider<ModerationRepository>(
  (ref) => MockModerationRepository(),
);

/// Session-lived only (`InMemoryKeyValueStore`, no cross-restart
/// persistence) — matching every other admin_app mock repository above,
/// none of which persist across a restart either. This is also, today, a
/// *separate* in-memory realm from `game_app`'s own
/// `dailyGameRepositoryProvider`: the two apps have no shared backend
/// yet, so a manual override set here does not become visible to
/// `game_app` until one exists — see `docs/daily-game.md`. The
/// repository contract and this screen are real and fully exercised by
/// tests either way; only the cross-app live wiring is pending a backend,
/// identical to every other admin capability (users, reports, bans, ...).
final dailyGameRepositoryProvider = Provider<DailyGameRepository>(
  (ref) => MockDailyGameRepository(store: InMemoryKeyValueStore()),
);

/// Seeds a couple of mock reports once per app session so the report
/// list screen has something to show — see `tools/seed_data/README.md`
/// for the equivalent seeding approach used elsewhere in the workspace.
final adminSeedDataProvider = FutureProvider<void>((ref) async {
  final repository = ref.watch(moderationRepositoryProvider);
  await repository.submitReport(
    reporterUserId: 'dev-user-1',
    targetUserId: 'dev-user-2',
    category: ReportCategory.harassment,
    description: 'Sent abusive messages during a match.',
  );
  await repository.submitReport(
    reporterUserId: 'dev-user-3',
    targetUserId: 'dev-user-4',
    category: ReportCategory.cheating,
    description: 'Suspiciously fast, always-correct answers.',
  );
});

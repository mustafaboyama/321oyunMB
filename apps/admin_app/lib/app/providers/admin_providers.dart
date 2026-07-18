import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moderation_domain/moderation_domain.dart';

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

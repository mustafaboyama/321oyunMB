import 'package:equatable/equatable.dart';

/// The 8 admin roles from spec §32. Role-gating in the admin UI (route
/// guards, hidden buttons) is a UX convenience only — it is NOT a
/// security boundary. Production authorization must be enforced
/// server-side on every request; never rely on hiding a button (see
/// `docs/security.md`).
enum AdminRole {
  superAdmin,
  gameAdmin,
  contentEditor,
  moderator,
  support,
  analyst,
  marketing,
  readOnly,
}

enum AdminPermission {
  viewDashboard,
  manageUsers,
  manageReports,
  manageBans,
  manageAchievements,
  manageBadges,
  manageQuestions,
  manageGameConfig,
  manageLeaderboards,
  manageNotifications,
  manageAnnouncements,
  manageTournaments,
  manageTickets,
  viewAnalytics,
  viewAuditLogs,
}

final class AdminPermissions extends Equatable {
  const AdminPermissions._(this._permissions);

  final Set<AdminPermission> _permissions;

  bool has(AdminPermission permission) => _permissions.contains(permission);

  static AdminPermissions forRole(AdminRole role) {
    return switch (role) {
      AdminRole.superAdmin => AdminPermissions._(
        AdminPermission.values.toSet(),
      ),
      AdminRole.gameAdmin => const AdminPermissions._({
        AdminPermission.viewDashboard,
        AdminPermission.manageQuestions,
        AdminPermission.manageGameConfig,
        AdminPermission.manageLeaderboards,
        AdminPermission.manageTournaments,
      }),
      AdminRole.contentEditor => const AdminPermissions._({
        AdminPermission.viewDashboard,
        AdminPermission.manageQuestions,
        AdminPermission.manageAchievements,
        AdminPermission.manageBadges,
      }),
      AdminRole.moderator => const AdminPermissions._({
        AdminPermission.viewDashboard,
        AdminPermission.manageUsers,
        AdminPermission.manageReports,
        AdminPermission.manageBans,
      }),
      AdminRole.support => const AdminPermissions._({
        AdminPermission.viewDashboard,
        AdminPermission.manageUsers,
        AdminPermission.manageReports,
      }),
      AdminRole.analyst => const AdminPermissions._({
        AdminPermission.viewDashboard,
        AdminPermission.viewAnalytics,
        AdminPermission.viewAuditLogs,
      }),
      AdminRole.marketing => const AdminPermissions._({
        AdminPermission.viewDashboard,
        AdminPermission.manageAnnouncements,
      }),
      AdminRole.readOnly => const AdminPermissions._({
        AdminPermission.viewDashboard,
      }),
    };
  }

  @override
  List<Object?> get props => [_permissions];
}

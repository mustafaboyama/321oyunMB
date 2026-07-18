import 'package:flutter/material.dart';
import 'package:moderation_domain/moderation_domain.dart';

/// Every admin module as data (spec §32) — the sidebar filters this list
/// by the signed-in admin's [AdminPermission]s; it never hardcodes a
/// per-role widget tree. This is a UI convenience only: hiding a link
/// here does not stand in for real server-side authorization (see
/// `moderation_domain`'s `AdminPermissions` doc comment).
final class AdminModule {
  const AdminModule({
    required this.label,
    required this.icon,
    required this.route,
    required this.permission,
    required this.isImplemented,
  });

  final String label;
  final IconData icon;
  final String route;
  final AdminPermission permission;

  /// `false` renders a "not built yet" placeholder rather than real data.
  final bool isImplemented;
}

const List<AdminModule> adminModules = [
  AdminModule(
    label: 'Dashboard',
    icon: Icons.dashboard_outlined,
    route: '/dashboard',
    permission: AdminPermission.viewDashboard,
    isImplemented: true,
  ),
  AdminModule(
    label: 'Users',
    icon: Icons.people_outline,
    route: '/users',
    permission: AdminPermission.manageUsers,
    isImplemented: true,
  ),
  AdminModule(
    label: 'Reports',
    icon: Icons.flag_outlined,
    route: '/reports',
    permission: AdminPermission.manageReports,
    isImplemented: true,
  ),
  AdminModule(
    label: 'Bans',
    icon: Icons.block_outlined,
    route: '/bans',
    permission: AdminPermission.manageBans,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Achievements',
    icon: Icons.emoji_events_outlined,
    route: '/achievements',
    permission: AdminPermission.manageAchievements,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Badges',
    icon: Icons.military_tech_outlined,
    route: '/badges',
    permission: AdminPermission.manageBadges,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Questions',
    icon: Icons.quiz_outlined,
    route: '/questions',
    permission: AdminPermission.manageQuestions,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Game Configuration',
    icon: Icons.tune_outlined,
    route: '/game-config',
    permission: AdminPermission.manageGameConfig,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Leaderboards',
    icon: Icons.leaderboard_outlined,
    route: '/leaderboards',
    permission: AdminPermission.manageLeaderboards,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Notifications',
    icon: Icons.notifications_outlined,
    route: '/notifications',
    permission: AdminPermission.manageNotifications,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Announcements',
    icon: Icons.campaign_outlined,
    route: '/announcements',
    permission: AdminPermission.manageAnnouncements,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Tournaments',
    icon: Icons.emoji_events,
    route: '/tournaments',
    permission: AdminPermission.manageTournaments,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Tickets',
    icon: Icons.confirmation_number_outlined,
    route: '/tickets',
    permission: AdminPermission.manageTickets,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Analytics',
    icon: Icons.query_stats_outlined,
    route: '/analytics',
    permission: AdminPermission.viewAnalytics,
    isImplemented: false,
  ),
  AdminModule(
    label: 'Audit Logs',
    icon: Icons.history_outlined,
    route: '/audit-logs',
    permission: AdminPermission.viewAuditLogs,
    isImplemented: false,
  ),
];

/// Read-model for the admin user list. Deliberately not `auth_domain`'s
/// `AuthUser` — the admin app manages users as an operations surface, not
/// as an authentication client, and a real backend's admin user-search
/// endpoint will likely return a different shape than the client auth
/// session does. Mock data only; no backend.
final class AdminUserSummary {
  const AdminUserSummary({
    required this.playerId,
    required this.username,
    required this.displayName,
    required this.emailVerified,
    required this.isTestAccount,
    required this.createdAt,
  });

  final String playerId;
  final String username;
  final String displayName;
  final bool emailVerified;
  final bool isTestAccount;
  final DateTime createdAt;
}

final List<AdminUserSummary> mockAdminUsers = [
  AdminUserSummary(
    playerId: '5831047296',
    username: 'mustafaboyama',
    displayName: 'Mustafa Boyama',
    emailVerified: true,
    isTestAccount: false,
    createdAt: DateTime(2026, 2, 10),
  ),
  AdminUserSummary(
    playerId: '4127589301',
    username: 'kaanyildiz',
    displayName: 'Kaan Yıldız',
    emailVerified: false,
    isTestAccount: false,
    createdAt: DateTime(2026, 3, 22),
  ),
  AdminUserSummary(
    playerId: '9081726354',
    username: 'dev.test.one',
    displayName: 'QA Test One',
    emailVerified: true,
    isTestAccount: true,
    createdAt: DateTime(2026, 1, 1),
  ),
];

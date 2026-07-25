import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:moderation_domain/moderation_domain.dart';

import '../../features/auth/presentation/screens/admin_login_screen.dart';
import '../../features/dashboard/presentation/screens/dashboard_screen.dart';
import '../../features/game_config/presentation/screens/daily_game_override_screen.dart';
import '../../features/reports/presentation/screens/report_list_screen.dart';
import '../../features/users/presentation/screens/user_list_screen.dart';
import '../../shell/presentation/widgets/admin_shell.dart';
import '../admin_modules.dart';
import '../providers/admin_providers.dart';
import 'module_placeholder_screen.dart';

final class _AdminRouterRefreshNotifier extends ChangeNotifier {
  _AdminRouterRefreshNotifier(Ref ref) {
    ref.listen(adminAuthControllerProvider, (_, _) => notifyListeners());
  }
}

/// Route guards (spec §32): unauthenticated users can only reach
/// `/login`; signed-in admins are bounced away from `/login` and away
/// from any module their role lacks permission for — but see
/// `moderation_domain`'s `AdminPermissions` doc comment: this is a UI
/// convenience, not real authorization.
String? _redirect(Ref ref, GoRouterState state) {
  final session = ref.read(adminAuthControllerProvider);
  final location = state.matchedLocation;

  if (session is AdminSignedOut) {
    return location == '/login' ? null : '/login';
  }

  final admin = (session as AdminSignedIn).user;
  if (location == '/login') return '/dashboard';

  final permissions = AdminPermissions.forRole(admin.role);
  final module = adminModules.where((m) => location.startsWith(m.route));
  if (module.isNotEmpty && !permissions.has(module.first.permission)) {
    final firstAllowed = adminModules.firstWhere(
      (m) => permissions.has(m.permission),
    );
    return firstAllowed.route;
  }
  return null;
}

final adminRouterProvider = Provider<GoRouter>((ref) {
  return GoRouter(
    initialLocation: '/login',
    refreshListenable: _AdminRouterRefreshNotifier(ref),
    redirect: (context, state) => _redirect(ref, state),
    routes: [
      GoRoute(
        path: '/login',
        builder: (context, state) => const AdminLoginScreen(),
      ),
      ShellRoute(
        builder: (context, state, child) => AdminShell(child: child),
        routes: [
          GoRoute(
            path: '/dashboard',
            builder: (context, state) => const DashboardScreen(),
          ),
          GoRoute(
            path: '/users',
            builder: (context, state) => const UserListScreen(),
          ),
          GoRoute(
            path: '/reports',
            builder: (context, state) => const ReportListScreen(),
          ),
          GoRoute(
            path: '/game-config',
            builder: (context, state) => const DailyGameOverrideScreen(),
          ),
          for (final module in adminModules.where((m) => !m.isImplemented))
            GoRoute(
              path: module.route,
              builder: (context, state) =>
                  ModulePlaceholderScreen(title: module.label),
            ),
        ],
      ),
    ],
  );
});

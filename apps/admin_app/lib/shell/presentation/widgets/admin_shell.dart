import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:moderation_domain/moderation_domain.dart';

import '../../../app/admin_modules.dart';
import '../../../app/providers/admin_providers.dart';

/// One filtered module list drives every layout (spec §18's "no separate
/// business logic per layout" applies here too) — only the chrome
/// (permanent sidebar vs. a drawer) differs by [LayoutSize].
class AdminShell extends ConsumerWidget {
  const AdminShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final session = ref.watch(adminAuthControllerProvider);
    final admin = session is AdminSignedIn ? session.user : null;
    if (admin == null) return child;

    final permissions = AdminPermissions.forRole(admin.role);
    final visibleModules = adminModules
        .where((m) => permissions.has(m.permission))
        .toList();
    final location = GoRouterState.of(context).uri.toString();
    final layoutSize = layoutSizeOf(context);

    final nav = _AdminNav(
      modules: visibleModules,
      currentLocation: location,
      admin: admin,
      onSignOut: () => ref.read(adminAuthControllerProvider.notifier).signOut(),
    );

    if (layoutSize == LayoutSize.mobile) {
      return Scaffold(
        appBar: AppBar(title: const Text('3 2 1! Admin')),
        drawer: Drawer(child: nav),
        body: child,
      );
    }

    return Scaffold(
      body: Row(
        children: [
          SizedBox(width: 260, child: nav),
          const VerticalDivider(width: 1),
          Expanded(child: child),
        ],
      ),
    );
  }
}

class _AdminNav extends StatelessWidget {
  const _AdminNav({
    required this.modules,
    required this.currentLocation,
    required this.admin,
    required this.onSignOut,
  });

  final List<AdminModule> modules;
  final String currentLocation;
  final AdminUser admin;
  final VoidCallback onSignOut;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                '3 2 1! Admin',
                style: Theme.of(context).textTheme.titleMedium,
              ),
              const SizedBox(height: 4),
              Text(
                '${admin.username} · ${admin.role.name}',
                style: Theme.of(context).textTheme.labelSmall,
              ),
            ],
          ),
        ),
        const Divider(height: 1),
        Expanded(
          child: ListView(
            children: [
              for (final module in modules)
                ListTile(
                  leading: Icon(module.icon),
                  title: Text(module.label),
                  trailing: module.isImplemented
                      ? null
                      : const AppBadge(label: 'Preview'),
                  selected: currentLocation.startsWith(module.route),
                  onTap: () => context.go(module.route),
                ),
            ],
          ),
        ),
        const Divider(height: 1),
        ListTile(
          leading: const Icon(Icons.logout_outlined),
          title: const Text('Sign out'),
          onTap: onSignOut,
        ),
      ],
    );
  }
}

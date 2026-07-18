import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

/// One configurable destination list drives all three chrome variants
/// (spec §18: "Do not create separate business logic for each layout") —
/// only the surrounding widget differs by [LayoutSize].
final class _ShellDestination {
  const _ShellDestination({
    required this.icon,
    required this.selectedIcon,
    required this.label,
    required this.route,
  });

  final IconData icon;
  final IconData selectedIcon;
  final String label;
  final String route;
}

class AppShell extends StatelessWidget {
  const AppShell({required this.child, super.key});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = GoRouterState.of(context).uri.toString();

    final destinations = [
      _ShellDestination(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        label: l10n.navHome,
        route: '/home',
      ),
      _ShellDestination(
        icon: Icons.sports_esports_outlined,
        selectedIcon: Icons.sports_esports,
        label: l10n.navGames,
        route: '/games',
      ),
      _ShellDestination(
        icon: Icons.bolt_outlined,
        selectedIcon: Icons.bolt,
        label: l10n.navOnline,
        route: '/online',
      ),
      _ShellDestination(
        icon: Icons.leaderboard_outlined,
        selectedIcon: Icons.leaderboard,
        label: l10n.navLeaderboard,
        route: '/leaderboard',
      ),
      _ShellDestination(
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        label: l10n.navProfile,
        route: '/profile',
      ),
    ];

    var selectedIndex = destinations.indexWhere(
      (d) => location.startsWith(d.route),
    );
    if (selectedIndex == -1) selectedIndex = 0;

    void onSelect(int index) => context.go(destinations[index].route);

    final layoutSize = layoutSizeOf(context);
    return switch (layoutSize) {
      LayoutSize.mobile => Scaffold(
        body: child,
        bottomNavigationBar: NavigationBar(
          selectedIndex: selectedIndex,
          onDestinationSelected: onSelect,
          destinations: [
            for (final d in destinations)
              NavigationDestination(
                icon: Icon(d.icon),
                selectedIcon: Icon(d.selectedIcon),
                label: d.label,
              ),
          ],
        ),
      ),
      LayoutSize.tablet => Scaffold(
        body: Row(
          children: [
            NavigationRail(
              selectedIndex: selectedIndex,
              onDestinationSelected: onSelect,
              labelType: NavigationRailLabelType.all,
              destinations: [
                for (final d in destinations)
                  NavigationRailDestination(
                    icon: Icon(d.icon),
                    selectedIcon: Icon(d.selectedIcon),
                    label: Text(d.label),
                  ),
              ],
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      ),
      LayoutSize.desktop => Scaffold(
        body: Row(
          children: [
            SizedBox(
              width: 240,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Padding(
                    padding: const EdgeInsets.all(AppSpacing.md),
                    child: Text(
                      l10n.appName,
                      style: Theme.of(context).textTheme.titleMedium,
                    ),
                  ),
                  for (var i = 0; i < destinations.length; i++)
                    ListTile(
                      leading: Icon(
                        i == selectedIndex
                            ? destinations[i].selectedIcon
                            : destinations[i].icon,
                      ),
                      title: Text(destinations[i].label),
                      selected: i == selectedIndex,
                      onTap: () => onSelect(i),
                    ),
                ],
              ),
            ),
            const VerticalDivider(width: 1),
            Expanded(child: child),
          ],
        ),
      ),
    };
  }
}

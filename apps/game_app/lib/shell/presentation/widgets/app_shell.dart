import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:localization/localization.dart';

/// One configurable destination list drives all three chrome variants
/// (spec §18: "Do not create separate business logic for each layout") —
/// only the surrounding widget differs by [LayoutSize]. Order matches
/// spec: Home, Tournament, Games, Market, Profile — Games is
/// deliberately the middle entry so it's the one the mobile bar raises
/// and emphasizes (see [_emphasizedIndex]).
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

const int _emphasizedIndex = 2; // Games

class AppShell extends StatelessWidget {
  const AppShell({
    required this.child,
    this.selectedIndexOverride,
    this.interactive = true,
    super.key,
  });

  final Widget child;

  /// Bypasses reading the selected tab from `GoRouterState` — for reusing
  /// this chrome as a tutorial-preview backdrop, where [child] isn't
  /// actually the page matched by the current route (the current route is
  /// `/tutorial`) so deriving the index from the URL would pick the wrong
  /// tab (or silently fall back to index 0) instead of the tab the
  /// tutorial step is actually describing. `null` in every real
  /// navigation usage — see `TutorialScreenPreview`.
  final int? selectedIndexOverride;

  /// `false` disables tapping a destination — used for the same preview
  /// case above so a stray tap during the tutorial can never trigger a
  /// real navigation. Callers should still wrap the whole preview in an
  /// `IgnorePointer` too; this is a second, independent guard, not a
  /// substitute for it.
  final bool interactive;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final location = selectedIndexOverride == null
        ? GoRouterState.of(context).uri.toString()
        : null;

    final destinations = [
      _ShellDestination(
        icon: Icons.home_outlined,
        selectedIcon: Icons.home,
        label: l10n.navHome,
        route: '/home',
      ),
      _ShellDestination(
        icon: Icons.emoji_events_outlined,
        selectedIcon: Icons.emoji_events,
        label: l10n.navTournament,
        route: '/tournament',
      ),
      _ShellDestination(
        icon: Icons.sports_esports_outlined,
        selectedIcon: Icons.sports_esports,
        label: l10n.navGames,
        route: '/games',
      ),
      _ShellDestination(
        icon: Icons.storefront_outlined,
        selectedIcon: Icons.storefront,
        label: l10n.navMarket,
        route: '/market',
      ),
      _ShellDestination(
        icon: Icons.person_outline,
        selectedIcon: Icons.person,
        label: l10n.navProfile,
        route: '/profile',
      ),
    ];

    var selectedIndex =
        selectedIndexOverride ??
        destinations.indexWhere((d) => location!.startsWith(d.route));
    if (selectedIndex == -1) selectedIndex = 0;

    void onSelect(int index) {
      if (interactive) context.go(destinations[index].route);
    }

    final layoutSize = layoutSizeOf(context);
    return switch (layoutSize) {
      LayoutSize.mobile => Scaffold(
        body: child,
        bottomNavigationBar: _MobileBottomNav(
          destinations: destinations,
          selectedIndex: selectedIndex,
          onSelect: onSelect,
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
                for (var i = 0; i < destinations.length; i++)
                  NavigationRailDestination(
                    icon: Icon(
                      destinations[i].icon,
                      color: i == _emphasizedIndex
                          ? AppColors.primaryGreenDark
                          : null,
                    ),
                    selectedIcon: Icon(destinations[i].selectedIcon),
                    label: Text(destinations[i].label),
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
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Align(
                      alignment: Alignment.centerLeft,
                      child: BrandLogo(tileSize: 26),
                    ),
                  ),
                  for (var i = 0; i < destinations.length; i++)
                    ListTile(
                      leading: Icon(
                        i == selectedIndex
                            ? destinations[i].selectedIcon
                            : destinations[i].icon,
                        color: i == _emphasizedIndex && i != selectedIndex
                            ? AppColors.primaryGreenDark
                            : null,
                      ),
                      title: Text(
                        destinations[i].label,
                        style: i == _emphasizedIndex
                            ? const TextStyle(fontWeight: FontWeight.w700)
                            : null,
                      ),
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

/// A custom bottom bar (not the stock `NavigationBar`) specifically so
/// the middle "Games" destination can be raised and rendered as a larger,
/// contrast-filled circle (spec: "Ortadaki 'Oyunlar' sekmesi diğerlerinden
/// daha belirgin olsun ... ancak diğer sekmeleri kapatmamalı") — each
/// destination, including the emphasized one, still gets an equal
/// `Expanded` slot, so the raised circle stays confined to its own slot
/// and never overlaps a neighboring tab's tap target.
class _MobileBottomNav extends StatelessWidget {
  const _MobileBottomNav({
    required this.destinations,
    required this.selectedIndex,
    required this.onSelect,
  });

  final List<_ShellDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelect;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.surface,
      child: SafeArea(
        top: false,
        // 72, not 64: the emphasized item's raised circle (52) + spacing
        // (2) + label needs ~70 of vertical room on its own — 64 clipped
        // its label by a few pixels (a real `RenderFlex overflowed`
        // caught by `app_shell_test.dart`, not a stylistic choice). The
        // plain `_NavItem`s stay centered in the extra space either way.
        child: SizedBox(
          height: 72,
          child: Row(
            children: [
              for (var i = 0; i < destinations.length; i++)
                Expanded(
                  child: i == _emphasizedIndex
                      ? _EmphasizedNavItem(
                          destination: destinations[i],
                          selected: selectedIndex == i,
                          onTap: () => onSelect(i),
                        )
                      : _NavItem(
                          destination: destinations[i],
                          selected: selectedIndex == i,
                          onTap: () => onSelect(i),
                        ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}

class _NavItem extends StatelessWidget {
  const _NavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final color = selected
        ? AppColors.primaryGreenDark
        : AppColors.textSecondary;
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkResponse(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(
              selected ? destination.selectedIcon : destination.icon,
              color: color,
              size: 24,
            ),
            const SizedBox(height: 2),
            Text(
              destination.label,
              style: TextStyle(
                fontSize: 11,
                color: color,
                fontWeight: selected ? FontWeight.w700 : FontWeight.w500,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ],
        ),
      ),
    );
  }
}

/// The raised, contrast-filled center "Games" button — a circle that
/// floats above the bar's baseline rather than a taller bar item, so it
/// visually pops without changing the bar's own height or pushing
/// neighboring items around.
class _EmphasizedNavItem extends StatelessWidget {
  const _EmphasizedNavItem({
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final _ShellDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: InkResponse(
        onTap: onTap,
        radius: 40,
        child: Transform.translate(
          offset: const Offset(0, -12),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Container(
                width: 52,
                height: 52,
                alignment: Alignment.center,
                decoration: BoxDecoration(
                  color: selected
                      ? AppColors.primaryGreenDark
                      : AppColors.primaryGreen,
                  shape: BoxShape.circle,
                  border: Border.all(color: AppColors.surface, width: 3),
                  boxShadow: AppShadows.medium,
                ),
                child: Icon(
                  selected ? destination.selectedIcon : destination.icon,
                  color: Colors.white,
                  size: 26,
                ),
              ),
              const SizedBox(height: 2),
              Text(
                destination.label,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.w700,
                  color: AppColors.primaryGreenDark,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

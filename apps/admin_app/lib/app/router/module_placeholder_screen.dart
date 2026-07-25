import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

/// Rendered for every admin module not yet built (spec §32: Bans,
/// Achievements, Badges, Questions, Game Configuration, Leaderboards,
/// Notifications, Announcements, Tournaments, Tickets, Analytics, Audit
/// Logs). Route guards + the role model already exist; the CRUD screens
/// themselves do not — see `docs/roadmap.md`.
class ModulePlaceholderScreen extends StatelessWidget {
  const ModulePlaceholderScreen({required this.title, super.key});

  final String title;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: ComingSoonPlaceholder(
        title: title,
        previewLabel: 'Preview',
        description:
            'This module is scaffolded (route + role permission exist) but not built yet.',
        icon: Icons.build_outlined,
      ),
    );
  }
}

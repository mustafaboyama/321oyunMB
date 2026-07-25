import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';

import '../../domain/admin_user_summary.dart';

class UserListScreen extends StatelessWidget {
  const UserListScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Users')),
      body: ResponsivePageContainer(
        maxWidth: 1100,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: DataTable(
              columns: const [
                DataColumn(label: Text('Player ID')),
                DataColumn(label: Text('Username')),
                DataColumn(label: Text('Display name')),
                DataColumn(label: Text('Verified')),
                DataColumn(label: Text('Joined')),
                DataColumn(label: Text('Flags')),
              ],
              rows: [
                for (final user in mockAdminUsers)
                  DataRow(
                    cells: [
                      DataCell(Text(user.playerId)),
                      DataCell(Text('@${user.username}')),
                      DataCell(Text(user.displayName)),
                      DataCell(
                        AppBadge(
                          label: user.emailVerified ? 'Verified' : 'Unverified',
                          tone: user.emailVerified
                              ? AppBadgeTone.success
                              : AppBadgeTone.warning,
                        ),
                      ),
                      DataCell(
                        Text(
                          '${user.createdAt.year}-${user.createdAt.month.toString().padLeft(2, '0')}-${user.createdAt.day.toString().padLeft(2, '0')}',
                        ),
                      ),
                      DataCell(
                        user.isTestAccount
                            ? const AppBadge(
                                label: 'Test account',
                                tone: AppBadgeTone.info,
                              )
                            : const SizedBox.shrink(),
                      ),
                    ],
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

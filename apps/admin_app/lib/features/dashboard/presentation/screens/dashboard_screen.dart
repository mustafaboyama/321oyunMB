import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../users/domain/admin_user_summary.dart';
import '../../../../app/providers/admin_providers.dart';

class DashboardScreen extends ConsumerWidget {
  const DashboardScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final reportsAsync = ref.watch(adminSeedDataProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Dashboard')),
      body: ResponsivePageContainer(
        maxWidth: 1100,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: reportsAsync.when(
            loading: () => const LoadingStateView(),
            error: (error, stackTrace) =>
                ErrorStateView(message: 'Could not load dashboard data.'),
            data: (_) => FutureBuilder(
              future: ref.watch(moderationRepositoryProvider).getReports(),
              builder: (context, snapshot) {
                final reportCount = snapshot.data?.length ?? 0;
                return GridView.count(
                  crossAxisCount: 4,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: AppSpacing.md,
                  crossAxisSpacing: AppSpacing.md,
                  childAspectRatio: 1.6,
                  children: [
                    StatCard(
                      label: 'Total users (mock)',
                      value: '${mockAdminUsers.length}',
                      icon: Icons.people_outline,
                    ),
                    StatCard(
                      label: 'Open reports',
                      value: '$reportCount',
                      icon: Icons.flag_outlined,
                    ),
                    const StatCard(
                      label: 'Active bans',
                      value: '0',
                      icon: Icons.block_outlined,
                    ),
                    const StatCard(
                      label: 'Test accounts',
                      value: '1',
                      icon: Icons.science_outlined,
                    ),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

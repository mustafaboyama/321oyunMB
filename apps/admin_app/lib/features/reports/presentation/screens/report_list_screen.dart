import 'package:design_system/design_system.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:moderation_domain/moderation_domain.dart';

import '../../../../app/providers/admin_providers.dart';

class ReportListScreen extends ConsumerWidget {
  const ReportListScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final seedAsync = ref.watch(adminSeedDataProvider);

    return Scaffold(
      appBar: AppBar(title: const Text('Reports')),
      body: ResponsivePageContainer(
        maxWidth: 1100,
        child: Padding(
          padding: const EdgeInsets.all(AppSpacing.md),
          child: seedAsync.when(
            loading: () => const LoadingStateView(),
            error: (error, stackTrace) =>
                const ErrorStateView(message: 'Could not load reports.'),
            data: (_) => FutureBuilder<List<Report>>(
              future: ref.watch(moderationRepositoryProvider).getReports(),
              builder: (context, snapshot) {
                final reports = snapshot.data;
                if (reports == null) return const LoadingStateView();
                if (reports.isEmpty) {
                  return const EmptyStateView(
                    title: 'No reports',
                    message: 'Nothing to review right now.',
                  );
                }
                return ListView.separated(
                  itemCount: reports.length,
                  separatorBuilder: (context, index) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final report = reports[index];
                    return AppCard(
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  report.category.name,
                                  style: Theme.of(context).textTheme.bodyLarge,
                                ),
                                const SizedBox(height: 2),
                                Text(
                                  report.description,
                                  style: Theme.of(context).textTheme.bodyMedium,
                                ),
                                const SizedBox(height: 4),
                                Text(
                                  'Reporter ${report.reporterUserId} → target ${report.targetUserId}',
                                  style: Theme.of(context).textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          AppBadge(
                            label: report.status.name,
                            tone: _statusTone(report.status),
                          ),
                        ],
                      ),
                    );
                  },
                );
              },
            ),
          ),
        ),
      ),
    );
  }

  AppBadgeTone _statusTone(ReportStatus status) => switch (status) {
    ReportStatus.pending => AppBadgeTone.warning,
    ReportStatus.reviewed => AppBadgeTone.info,
    ReportStatus.actioned => AppBadgeTone.success,
    ReportStatus.dismissed => AppBadgeTone.neutral,
  };
}

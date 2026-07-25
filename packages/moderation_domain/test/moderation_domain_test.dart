import 'package:moderation_domain/moderation_domain.dart';
import 'package:test/test.dart';

void main() {
  group('MockModerationRepository', () {
    test('submitReport creates a pending report', () async {
      final repository = MockModerationRepository();
      final report = await repository.submitReport(
        reporterUserId: 'u1',
        targetUserId: 'u2',
        category: ReportCategory.harassment,
        description: 'Abusive messages',
      );
      expect(report.status, ReportStatus.pending);
    });

    test('updateReportStatus updates status and moderator notes', () async {
      final repository = MockModerationRepository();
      final report = await repository.submitReport(
        reporterUserId: 'u1',
        targetUserId: 'u2',
        category: ReportCategory.spam,
        description: 'Spam messages',
      );
      await repository.updateReportStatus(
        reportId: report.id,
        status: ReportStatus.actioned,
        moderatorNotes: 'Banned for 7 days',
      );
      final updated = (await repository.getReports()).single;
      expect(updated.status, ReportStatus.actioned);
      expect(updated.moderatorNotes, 'Banned for 7 days');
    });

    test('a temporary ban is active only within its window', () async {
      final repository = MockModerationRepository();
      final now = DateTime.now();
      await repository.banUser(
        userId: 'u2',
        type: BanType.temporary,
        reason: 'Cheating',
        endAt: now.add(const Duration(days: 1)),
      );
      // banUser() stamps startAt with its own DateTime.now(), which is
      // microseconds after the `now` captured above — check a moment
      // that is unambiguously inside the ban window instead of `now`
      // itself.
      final duringBan = now.add(const Duration(hours: 1));
      final activeBans = await repository.getActiveBans(duringBan);
      expect(activeBans.map((b) => b.userId), contains('u2'));

      final afterExpiry = await repository.getActiveBans(
        now.add(const Duration(days: 2)),
      );
      expect(afterExpiry, isEmpty);
    });

    test('unbanUser lifts an active ban', () async {
      final repository = MockModerationRepository();
      await repository.banUser(
        userId: 'u2',
        type: BanType.permanent,
        reason: 'Severe abuse',
      );
      await repository.unbanUser('u2');
      expect(await repository.getActiveBans(DateTime.now()), isEmpty);
    });
  });

  group('AdminPermissions', () {
    test('superAdmin has every permission', () {
      final permissions = AdminPermissions.forRole(AdminRole.superAdmin);
      for (final permission in AdminPermission.values) {
        expect(permissions.has(permission), isTrue);
      }
    });

    test('readOnly has only viewDashboard', () {
      final permissions = AdminPermissions.forRole(AdminRole.readOnly);
      expect(permissions.has(AdminPermission.viewDashboard), isTrue);
      expect(permissions.has(AdminPermission.manageBans), isFalse);
    });

    test('moderator can manage bans but not tournaments', () {
      final permissions = AdminPermissions.forRole(AdminRole.moderator);
      expect(permissions.has(AdminPermission.manageBans), isTrue);
      expect(permissions.has(AdminPermission.manageTournaments), isFalse);
    });
  });
}

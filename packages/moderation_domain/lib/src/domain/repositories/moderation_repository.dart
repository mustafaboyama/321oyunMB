import '../entities/ban.dart';
import '../entities/report.dart';

/// Scaffolded-only contract (spec §31). The only implementation is
/// [MockModerationRepository] — in-memory, development-only. Client-side
/// checks here are never authoritative — see `docs/security.md`.
abstract interface class ModerationRepository {
  Future<Report> submitReport({
    required String reporterUserId,
    required String targetUserId,
    required ReportCategory category,
    required String description,
    ReportEvidence? evidence,
  });

  Future<List<Report>> getReports({ReportStatus? status});

  Future<void> updateReportStatus({
    required String reportId,
    required ReportStatus status,
    String? moderatorNotes,
  });

  Future<Ban> banUser({
    required String userId,
    required BanType type,
    required String reason,
    DateTime? endAt,
  });

  Future<void> unbanUser(String userId);

  Future<List<Ban>> getActiveBans(DateTime now);
}

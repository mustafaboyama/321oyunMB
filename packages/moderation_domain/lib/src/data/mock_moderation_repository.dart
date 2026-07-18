import '../domain/entities/ban.dart';
import '../domain/entities/report.dart';
import '../domain/repositories/moderation_repository.dart';

/// DEVELOPMENT-ONLY in-memory [ModerationRepository]. No server-side
/// enforcement — see `docs/security.md`.
final class MockModerationRepository implements ModerationRepository {
  final List<Report> _reports = [];
  final List<Ban> _bans = [];
  int _idCounter = 0;

  @override
  Future<Report> submitReport({
    required String reporterUserId,
    required String targetUserId,
    required ReportCategory category,
    required String description,
    ReportEvidence? evidence,
  }) async {
    final report = Report(
      id: 'report-${_idCounter++}',
      reporterUserId: reporterUserId,
      targetUserId: targetUserId,
      category: category,
      description: description,
      status: ReportStatus.pending,
      createdAt: DateTime.now(),
      evidence: evidence,
    );
    _reports.add(report);
    return report;
  }

  @override
  Future<List<Report>> getReports({ReportStatus? status}) async =>
      status == null
      ? List.of(_reports)
      : _reports.where((r) => r.status == status).toList();

  @override
  Future<void> updateReportStatus({
    required String reportId,
    required ReportStatus status,
    String? moderatorNotes,
  }) async {
    final index = _reports.indexWhere((r) => r.id == reportId);
    if (index == -1) return;
    _reports[index] = _reports[index].copyWith(
      status: status,
      moderatorNotes: moderatorNotes,
    );
  }

  @override
  Future<Ban> banUser({
    required String userId,
    required BanType type,
    required String reason,
    DateTime? endAt,
  }) async {
    final ban = Ban(
      id: 'ban-${_idCounter++}',
      userId: userId,
      type: type,
      reason: reason,
      startAt: DateTime.now(),
      endAt: endAt,
    );
    _bans.add(ban);
    return ban;
  }

  @override
  Future<void> unbanUser(String userId) async {
    for (var i = 0; i < _bans.length; i++) {
      if (_bans[i].userId == userId && _bans[i].liftedAt == null) {
        _bans[i] = Ban(
          id: _bans[i].id,
          userId: _bans[i].userId,
          type: _bans[i].type,
          reason: _bans[i].reason,
          startAt: _bans[i].startAt,
          endAt: _bans[i].endAt,
          liftedAt: DateTime.now(),
        );
      }
    }
  }

  @override
  Future<List<Ban>> getActiveBans(DateTime now) async =>
      _bans.where((b) => b.isActiveAt(now)).toList();
}

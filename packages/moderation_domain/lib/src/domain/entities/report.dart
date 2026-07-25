import 'package:equatable/equatable.dart';

enum ReportCategory {
  harassment,
  cheating,
  inappropriateUsername,
  inappropriateContent,
  spam,
  other,
}

enum ReportStatus { pending, reviewed, actioned, dismissed }

final class ReportEvidence extends Equatable {
  const ReportEvidence({required this.description, this.attachmentUrl});

  final String description;
  final String? attachmentUrl;

  @override
  List<Object?> get props => [description, attachmentUrl];
}

final class Report extends Equatable {
  const Report({
    required this.id,
    required this.reporterUserId,
    required this.targetUserId,
    required this.category,
    required this.description,
    required this.status,
    required this.createdAt,
    this.evidence,
    this.moderatorNotes,
  });

  final String id;
  final String reporterUserId;
  final String targetUserId;
  final ReportCategory category;
  final String description;
  final ReportStatus status;
  final DateTime createdAt;
  final ReportEvidence? evidence;
  final String? moderatorNotes;

  Report copyWith({ReportStatus? status, String? moderatorNotes}) => Report(
    id: id,
    reporterUserId: reporterUserId,
    targetUserId: targetUserId,
    category: category,
    description: description,
    status: status ?? this.status,
    createdAt: createdAt,
    evidence: evidence,
    moderatorNotes: moderatorNotes ?? this.moderatorNotes,
  );

  @override
  List<Object?> get props => [
    id,
    reporterUserId,
    targetUserId,
    category,
    description,
    status,
    createdAt,
    evidence,
    moderatorNotes,
  ];
}

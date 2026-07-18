import 'package:equatable/equatable.dart';

enum BanType { temporary, permanent }

final class Ban extends Equatable {
  const Ban({
    required this.id,
    required this.userId,
    required this.type,
    required this.reason,
    required this.startAt,
    this.endAt,
    this.liftedAt,
  });

  final String id;
  final String userId;
  final BanType type;
  final String reason;
  final DateTime startAt;

  /// `null` for a [BanType.permanent] ban.
  final DateTime? endAt;

  /// Non-null once an admin has unbanned the user early.
  final DateTime? liftedAt;

  bool isActiveAt(DateTime time) {
    if (liftedAt != null && !time.isBefore(liftedAt!)) return false;
    if (type == BanType.permanent) return !time.isBefore(startAt);
    return !time.isBefore(startAt) && endAt != null && time.isBefore(endAt!);
  }

  @override
  List<Object?> get props => [
    id,
    userId,
    type,
    reason,
    startAt,
    endAt,
    liftedAt,
  ];
}

import 'package:equatable/equatable.dart';

/// `title`/`body` are server/admin-authored content (announcements a
/// moderator writes in the admin panel), not app UI chrome — unlike
/// screen text, this is legitimately dynamic and not sourced from ARB
/// files.
final class InAppMessage extends Equatable {
  const InAppMessage({
    required this.id,
    required this.userId,
    required this.title,
    required this.body,
    required this.isRead,
    required this.createdAt,
    this.deepLink,
  });

  final String id;
  final String userId;
  final String title;
  final String body;
  final bool isRead;
  final DateTime createdAt;
  final String? deepLink;

  InAppMessage copyWith({bool? isRead}) => InAppMessage(
    id: id,
    userId: userId,
    title: title,
    body: body,
    isRead: isRead ?? this.isRead,
    createdAt: createdAt,
    deepLink: deepLink,
  );

  @override
  List<Object?> get props => [
    id,
    userId,
    title,
    body,
    isRead,
    createdAt,
    deepLink,
  ];
}

enum AnnouncementAudience { everyone, targeted }

final class Announcement extends Equatable {
  const Announcement({
    required this.id,
    required this.title,
    required this.body,
    required this.startDate,
    required this.endDate,
    required this.isPopup,
    required this.audience,
    this.maxDisplayCount = 1,
    this.displayDaysOnLaunch = 1,
  });

  final String id;
  final String title;
  final String body;
  final DateTime startDate;
  final DateTime endDate;
  final bool isPopup;
  final AnnouncementAudience audience;

  /// Maximum number of times this announcement may be shown to one user.
  final int maxDisplayCount;

  /// If [isPopup], show on every app launch for this many days.
  final int displayDaysOnLaunch;

  bool isActiveAt(DateTime time) =>
      !time.isBefore(startDate) && !time.isAfter(endDate);

  @override
  List<Object?> get props => [
    id,
    title,
    body,
    startDate,
    endDate,
    isPopup,
    audience,
    maxDisplayCount,
    displayDaysOnLaunch,
  ];
}

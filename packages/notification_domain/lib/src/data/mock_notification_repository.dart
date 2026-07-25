import '../domain/entities/notification_entities.dart';
import '../domain/repositories/notification_repository.dart';

/// DEVELOPMENT-ONLY in-memory [NotificationRepository]. No push provider
/// is connected — see `docs/roadmap.md`.
final class MockNotificationRepository implements NotificationRepository {
  final Map<String, List<InAppMessage>> _messagesByUserId = {};

  static final List<Announcement> _mockAnnouncements = [
    Announcement(
      id: 'announcement-1',
      title: 'Welcome to the closed preview',
      body: 'Thanks for trying the app early — more games are on the way.',
      startDate: DateTime(2026, 1, 1),
      endDate: DateTime(2026, 12, 31),
      isPopup: false,
      audience: AnnouncementAudience.everyone,
    ),
  ];

  @override
  Future<List<InAppMessage>> getMessages(String userId) async =>
      List.of(_messagesByUserId[userId] ?? const []);

  @override
  Future<void> markRead({
    required String userId,
    required String messageId,
  }) async {
    final messages = _messagesByUserId[userId];
    if (messages == null) return;
    final index = messages.indexWhere((m) => m.id == messageId);
    if (index == -1) return;
    messages[index] = messages[index].copyWith(isRead: true);
  }

  @override
  Future<void> deleteMessage({
    required String userId,
    required String messageId,
  }) async {
    _messagesByUserId[userId]?.removeWhere((m) => m.id == messageId);
  }

  @override
  Future<List<Announcement>> getActiveAnnouncements(DateTime now) async =>
      _mockAnnouncements.where((a) => a.isActiveAt(now)).toList();
}

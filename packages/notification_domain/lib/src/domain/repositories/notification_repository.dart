import '../entities/notification_entities.dart';

/// Scaffolded-only contract (spec §30). The only implementation is
/// [MockNotificationRepository] — in-memory, development-only. No push
/// provider (FCM or otherwise) is connected.
abstract interface class NotificationRepository {
  Future<List<InAppMessage>> getMessages(String userId);

  Future<void> markRead({required String userId, required String messageId});

  Future<void> deleteMessage({
    required String userId,
    required String messageId,
  });

  Future<List<Announcement>> getActiveAnnouncements(DateTime now);
}

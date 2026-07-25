import 'package:notification_domain/notification_domain.dart';
import 'package:test/test.dart';

void main() {
  test(
    'getActiveAnnouncements returns announcements active at the given time',
    () async {
      final repository = MockNotificationRepository();
      final active = await repository.getActiveAnnouncements(
        DateTime(2026, 6, 1),
      );
      expect(active, isNotEmpty);

      final none = await repository.getActiveAnnouncements(
        DateTime(2030, 1, 1),
      );
      expect(none, isEmpty);
    },
  );

  test(
    'getMessages returns an empty list for a user with no messages',
    () async {
      final repository = MockNotificationRepository();
      expect(await repository.getMessages('u1'), isEmpty);
    },
  );
}

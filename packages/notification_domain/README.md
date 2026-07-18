# notification_domain

**Status: scaffolded only.** `InAppMessage` and `Announcement` models exist (read/unread status,
deep-link destination, start/end date, max display count, popup display-days-on-launch — spec
§30). No push notification provider (FCM or otherwise) is connected — this package models push
notifications conceptually but sends nothing.

`MockNotificationRepository` is in-memory with one seed announcement, development-only.

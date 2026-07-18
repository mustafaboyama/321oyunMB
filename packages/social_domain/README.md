# social_domain

**Status: scaffolded only.** Domain models and a `SocialRepository` contract for friend
requests, friendships, invite links, direct game invitations, blocking, and recent opponents
(spec §21) exist. `MockSocialRepository` is an in-memory, development-only implementation with
no backend, no push notifications on friend request, and no server-side validation.

Reporting a user is **not** duplicated here — see `moderation_domain`'s `Report` entity and
`ModerationRepository.submitReport`.

Not implemented: real-time friend presence, search indexing, invite-link deep linking, rate
limiting. No UI screens consume this package yet — `apps/game_app` renders a
`ComingSoonPlaceholder` on every social route.

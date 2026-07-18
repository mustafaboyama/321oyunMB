# moderation_domain

**Status: scaffolded only.** `Report` (category, evidence, status, moderator notes) and `Ban`
(temporary/permanent, with lift support) models exist, plus the 8-role `AdminRole`/`AdminPermission`
model used by `apps/admin_app` (spec §31/§32).

**`AdminPermissions` is a UI convenience only — it is not a security boundary.** Route
guards/hidden buttons built on it must never be treated as real authorization; a production
system must enforce every permission check server-side. See `docs/security.md`.

`MockModerationRepository` is in-memory, development-only. Username/clan-name/profile-image
moderation (spec §31) have no automated implementation — see `auth_domain`'s `UsernameFilter` for
the one piece of content moderation that does exist today.

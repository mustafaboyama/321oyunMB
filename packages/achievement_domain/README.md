# achievement_domain

**Status: scaffolded only.** `Achievement`, `Badge`, `BadgeAward`, and `AchievementProgress`
models exist, along with an `AchievementRuleEngine` interface (evaluated outside UI widgets, per
spec §23). `ThresholdAchievementRuleEngine` is a reference implementation; a production rule
engine may need composite/multi-stat conditions this does not support yet.

`MockAchievementRepository` always returns empty progress and zero badge awards for every user —
no player has unlocked anything, matching `profile_domain`'s empty-by-default lists. Admin-granted
and revoked badges (spec §23) are modeled in `BadgeAward` but have no admin UI wired up yet.

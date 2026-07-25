/// The tutorial's current content version. Bump this whenever
/// `apps/game_app`'s tutorial step content (title/body/background/which
/// screen each step highlights) changes meaningfully enough that a user
/// who already saw an older version should be shown the new one once —
/// see `OnboardingRepository.getLastSeenTutorialVersion`/
/// `setLastSeenTutorialVersion`.
///
/// Deliberately a version *number*, not a boolean "has seen tutorial"
/// flag: a plain boolean can only ever mean "seen the tutorial once,
/// ever" and has no way to distinguish "seen the current content" from
/// "saw an outdated version two releases ago." Day-to-day game content
/// changes (new game modes, new copy elsewhere in the app) must NOT bump
/// this — only a change to the tutorial's own steps should.
const int kCurrentTutorialVersion = 1;

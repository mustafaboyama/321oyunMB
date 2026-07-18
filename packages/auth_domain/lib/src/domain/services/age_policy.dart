/// Date-of-birth sanity checks and an intentionally undecided minimum-age
/// gate. [minimumAge] is `null` by default because the product has not
/// made a minimum-age decision yet (spec §14: "Do not hardcode final
/// underage restrictions without a product decision" — logged in
/// `docs/unresolved-decisions.md`). When a decision is made, set
/// [minimumAge] where this policy is constructed; no other code changes.
final class AgePolicy {
  const AgePolicy({this.minimumAge});

  final int? minimumAge;

  /// Rejects future dates and implausible ages (spec §14: "Prevent future
  /// dates. Validate impossible dates.").
  bool isPlausibleDateOfBirth(DateTime dateOfBirth, {required DateTime now}) {
    if (dateOfBirth.isAfter(now)) return false;
    final maxAgeInDays = 130 * 365;
    if (now.difference(dateOfBirth).inDays > maxAgeInDays) return false;
    return true;
  }

  /// `true` when no minimum-age policy has been decided yet, or the user
  /// meets it.
  bool meetsMinimumAge(DateTime dateOfBirth, {required DateTime now}) {
    final policyMinimum = minimumAge;
    if (policyMinimum == null) return true;
    return _ageInYears(dateOfBirth, now) >= policyMinimum;
  }

  int _ageInYears(DateTime dateOfBirth, DateTime now) {
    var age = now.year - dateOfBirth.year;
    final birthdayPassedThisYear =
        now.month > dateOfBirth.month ||
        (now.month == dateOfBirth.month && now.day >= dateOfBirth.day);
    if (!birthdayPassedThisYear) age--;
    return age;
  }
}

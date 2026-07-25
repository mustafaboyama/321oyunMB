/// Turkey has used a fixed UTC+3 offset with no daylight-saving
/// transitions since 2016 — so a constant offset is a safe, honest
/// stand-in for a full IANA timezone database dependency for this one
/// country, rather than pulling in a `timezone`-package dependency for a
/// value that never actually changes. If Turkey ever reintroduces DST,
/// this is the one place to update.
const Duration istanbulUtcOffset = Duration(hours: 3);

/// The Europe/Istanbul *calendar day* (midnight-to-midnight) that
/// [instant] falls in — always converts through UTC first, so two users
/// in different device timezones computing "today" from the same real
/// instant always agree on the same calendar day (spec: "Aynı gün içinde
/// bütün kullanıcılar aynı Günün Oyunu'nu görmeli"). The returned
/// [DateTime] is UTC-flagged with only year/month/day set — always
/// compare two calls of this function to each other, never to a
/// device-local `DateTime`.
///
/// This still ultimately reads [instant] (typically `DateTime.now()`),
/// so it cannot defend against a user deliberately changing their
/// device clock — that requires a real backend-supplied timestamp, which
/// does not exist yet in this mock-only app (see
/// `docs/unresolved-decisions.md`).
DateTime istanbulDateOnly(DateTime instant) {
  final istanbul = instant.toUtc().add(istanbulUtcOffset);
  return DateTime.utc(istanbul.year, istanbul.month, istanbul.day);
}

/// Whole calendar days between two [istanbulDateOnly] results — the input
/// to the daily rotation formula. Dart's `%` operator on `int` always
/// returns a non-negative result for a positive divisor (Euclidean
/// modulo), so a [date] before [epoch] still resolves to a valid,
/// well-defined rotation index rather than a negative one.
int daysSinceEpoch({required DateTime date, required DateTime epoch}) {
  return istanbulDateOnly(date).difference(istanbulDateOnly(epoch)).inDays;
}

import 'package:equatable/equatable.dart';

/// `2025-01-01` in UTC — an arbitrary, stable, in-the-past default so the
/// rotation has a well-defined answer for every day without a real
/// product decision on the "true" launch date having been made yet (see
/// `docs/unresolved-decisions.md`).
final DateTime kDefaultDailyGameEpoch = DateTime.utc(2025);

/// Configurable rotation starting point (spec: "Başlangıç tarihi/epoch
/// config üzerinden yönetilebilsin"), not a literal constant baked into
/// the rotation formula — changing this shifts which game the rotation
/// lands on for every day without needing a code change anywhere else.
final class DailyGameConfig extends Equatable {
  DailyGameConfig({DateTime? epoch}) : epoch = epoch ?? kDefaultDailyGameEpoch;

  /// Day zero of the rotation — `activeGames[0]` is "today's" pick on
  /// this exact Europe/Istanbul calendar day.
  final DateTime epoch;

  @override
  List<Object?> get props => [epoch];
}

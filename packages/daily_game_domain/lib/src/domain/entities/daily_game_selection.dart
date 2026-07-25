import 'package:equatable/equatable.dart';

/// Whether a given day's selection came from the deterministic rotation
/// or an admin's manual override — surfaced to callers (not just used
/// internally) so, e.g., an admin UI can show "currently: automatic" vs
/// "currently: manually set by X".
enum DailyGameSource { automatic, manual }

/// The resolved "Günün Oyunu" for one Europe/Istanbul calendar day — the
/// single, consistent result both the home screen's card and its "Hemen
/// Oyna" button read (spec: "Kart, Hemen Oyna butonu ve oyun route'u aynı
/// gameId üzerinden çalışmalı").
final class DailyGameSelection extends Equatable {
  const DailyGameSelection({
    required this.date,
    required this.gameId,
    required this.timezone,
    required this.source,
    required this.createdAt,
    this.createdBy,
  });

  /// The Europe/Istanbul calendar day this selection is for — always an
  /// `istanbulDateOnly`-normalized value.
  final DateTime date;

  final String gameId;

  /// Always `'Europe/Istanbul'` today — carried as data (not assumed by
  /// every reader) so a future multi-region rollout doesn't require
  /// widening this type.
  final String timezone;

  final DailyGameSource source;

  /// Admin username/id for a [DailyGameSource.manual] selection; `null`
  /// for [DailyGameSource.automatic].
  final String? createdBy;

  final DateTime createdAt;

  @override
  List<Object?> get props => [
    date,
    gameId,
    timezone,
    source,
    createdBy,
    createdAt,
  ];
}

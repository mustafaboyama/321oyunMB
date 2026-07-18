import 'package:equatable/equatable.dart';

enum MarketDirection { increased, decreased }

/// Contract + placeholder only (spec §26) — same licensed-market-value
/// blocker as Know the Value. No generator exists.
final class MarketTurbulencePrompt extends Equatable {
  const MarketTurbulencePrompt({
    required this.playerId,
    required this.fromYear,
    required this.toYear,
  });

  final String playerId;
  final int fromYear;
  final int toYear;

  @override
  List<Object?> get props => [playerId, fromYear, toYear];
}

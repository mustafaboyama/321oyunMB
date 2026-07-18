import 'package:equatable/equatable.dart';

/// Contract + placeholder only (spec §26): "Do not implement production
/// data until a licensed market-value source is selected." No generator
/// exists — see `docs/unresolved-decisions.md`.
final class KnowTheValuePrompt extends Equatable {
  const KnowTheValuePrompt({required this.playerId, required this.asOfYear});

  final String playerId;
  final int asOfYear;

  @override
  List<Object?> get props => [playerId, asOfYear];
}

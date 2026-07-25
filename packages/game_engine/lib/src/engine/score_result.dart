import 'package:equatable/equatable.dart';

/// The outcome of scoring a single answer. [points]/[maxPoints] rather than
/// a bare percentage so callers can sum raw points across a match without
/// re-deriving a max from a ratio.
final class ScoreResult extends Equatable {
  const ScoreResult({
    required this.points,
    required this.maxPoints,
    required this.isCorrect,
  });

  final int points;
  final int maxPoints;
  final bool isCorrect;

  double get ratio => maxPoints == 0 ? 0 : points / maxPoints;

  @override
  List<Object?> get props => [points, maxPoints, isCorrect];
}

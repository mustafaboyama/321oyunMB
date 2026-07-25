import 'package:equatable/equatable.dart';
import 'package:football_data/football_data.dart';

enum CareerStatType { appearances, goals, assists }

final class CareerBreakpointQuestion extends Equatable {
  const CareerBreakpointQuestion({
    required this.player,
    required this.statType,
    required this.correctValue,
  });

  final FootballPlayer player;
  final CareerStatType statType;
  final int correctValue;

  @override
  List<Object?> get props => [player, statType, correctValue];
}

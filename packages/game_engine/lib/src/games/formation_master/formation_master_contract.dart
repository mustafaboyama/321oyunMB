import 'package:equatable/equatable.dart';

/// One position in a historical lineup. `playerId == null` means this
/// slot is the one the user must fill in (spec §26: "Complete missing
/// players in a famous historical lineup"). Contract + mock data
/// structure only — no playable UI yet.
final class FormationSlot extends Equatable {
  const FormationSlot({required this.position, required this.playerId});

  /// e.g. `'GK'`, `'CB'`, `'ST'`.
  final String position;
  final String? playerId;

  @override
  List<Object?> get props => [position, playerId];
}

final class FormationMasterLineup extends Equatable {
  const FormationMasterLineup({
    required this.teamId,
    required this.seasonLabel,
    required this.slots,
  });

  final String teamId;
  final String seasonLabel;
  final List<FormationSlot> slots;

  @override
  List<Object?> get props => [teamId, seasonLabel, slots];
}

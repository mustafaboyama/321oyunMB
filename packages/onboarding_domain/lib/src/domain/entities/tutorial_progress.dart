import 'package:equatable/equatable.dart';

/// Tracks progress through the 10-step interactive tutorial (spec §17).
/// Step *content* (titles, body text, which UI element to highlight) is
/// defined as configuration in the consuming app — this entity only
/// tracks where the user is, not what the steps say.
final class TutorialProgress extends Equatable {
  const TutorialProgress({
    this.currentStepIndex = 0,
    this.totalSteps = 10,
    this.completed = false,
    this.skipped = false,
  });

  /// Zero-based index of the step currently shown (or last shown).
  final int currentStepIndex;
  final int totalSteps;
  final bool completed;
  final bool skipped;

  bool get isFinished => completed || skipped;

  /// 1-based step number for a "3 / 10" style progress label.
  int get displayStep => currentStepIndex + 1;

  TutorialProgress copyWith({
    int? currentStepIndex,
    bool? completed,
    bool? skipped,
  }) => TutorialProgress(
    currentStepIndex: currentStepIndex ?? this.currentStepIndex,
    totalSteps: totalSteps,
    completed: completed ?? this.completed,
    skipped: skipped ?? this.skipped,
  );

  @override
  List<Object?> get props => [currentStepIndex, totalSteps, completed, skipped];
}

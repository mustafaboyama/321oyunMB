import 'package:equatable/equatable.dart';

/// Outcome of a rewarded-ad attempt. Only [completed] should ever cause a
/// caller to grant a reward — [dismissedEarly] (the user closed/skipped
/// before it finished) and [failed] must never grant anything, and
/// [notAvailable] means no ad could be shown at all (e.g. no real
/// provider is wired up yet — see [UnavailableRewardedAdAdapter]).
enum AdResultStatus { completed, notAvailable, dismissedEarly, failed }

final class AdResult extends Equatable {
  const AdResult({required this.status});

  final AdResultStatus status;

  bool get isCompleted => status == AdResultStatus.completed;

  @override
  List<Object?> get props => [status];
}

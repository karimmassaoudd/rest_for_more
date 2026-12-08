/// A completed focus session as consumed by the Progress feature.
///
/// This deliberately has no storage concerns. When persistent focus history is
/// available, map its saved values to this model in a repository.
class FocusSessionProgress {
  const FocusSessionProgress({
    required this.startedAt,
    required this.actualFocus,
    required this.breakDuration,
    required this.breaksTaken,
    required this.endReason,
    this.plannedDuration,
    this.timeZoneAtStart,
    this.profileName = '',
  });

  final DateTime startedAt;
  final Duration actualFocus;
  final Duration breakDuration;
  final int breaksTaken;
  final FocusSessionEndReason endReason;
  final Duration? plannedDuration;
  final String? timeZoneAtStart;

  /// The focus profile that was used (Focus, Read, …), as it was named then.
  final String profileName;

  bool get completed => endReason == FocusSessionEndReason.completed;
}

enum FocusSessionEndReason { completed, stopped }

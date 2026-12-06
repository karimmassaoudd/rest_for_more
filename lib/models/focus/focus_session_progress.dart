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
  });

  final DateTime startedAt;
  final Duration actualFocus;
  final Duration breakDuration;
  final int breaksTaken;
  final FocusSessionEndReason endReason;
  final Duration? plannedDuration;
  final String? timeZoneAtStart;

  bool get completed => endReason == FocusSessionEndReason.completed;
}

enum FocusSessionEndReason { completed, stopped }

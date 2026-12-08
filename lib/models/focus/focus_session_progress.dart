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
    this.blockedAttempts = const {},
    this.emergencyUnlocks = 0,
    this.emergencyUnlockCancels = 0,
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

  /// Attempts to open a blocked app during the session, per app id.
  final Map<String, int> blockedAttempts;

  /// Emergency unlocks used during the session.
  final int emergencyUnlocks;

  /// Times the user opened Emergency unlock but chose "Stay focused".
  final int emergencyUnlockCancels;

  int get blockedAttemptsTotal =>
      blockedAttempts.values.fold(0, (sum, count) => sum + count);

  bool get completed => endReason == FocusSessionEndReason.completed;
}

enum FocusSessionEndReason { completed, stopped }

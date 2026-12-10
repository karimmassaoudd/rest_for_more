import '../../models/focus/focus_session_progress.dart';
import '../../models/focus/focus_session_record.dart';
import 'focus_session_history.dart';

/// Where the Progress page gets its focus sessions from.
abstract class FocusProgressRepository {
  Future<List<FocusSessionProgress>> loadSessions();
}

/// The real focus sessions, from the session history in the save file.
class SavedFocusProgressRepository implements FocusProgressRepository {
  const SavedFocusProgressRepository({
    this.history = const FocusSessionHistory(),
  });

  /// Replaceable in tests.
  final FocusSessionHistory history;

  @override
  Future<List<FocusSessionProgress>> loadSessions() async => [
    for (final record in await history.loadAll()) fromRecord(record),
  ];

  /// One saved session as the Progress page shows it.
  ///
  /// The start time is the clock time where the session started (its saved
  /// time zone), so it counts for the right day even after travel or a
  /// clock change. Time up = completed; stopped early or ended with an
  /// emergency unlock = stopped.
  static FocusSessionProgress fromRecord(FocusSessionRecord record) {
    final clock = record.startedAt.toUtc().add(
      Duration(minutes: record.utcOffsetMinutes),
    );
    return FocusSessionProgress(
      startedAt: DateTime(
        clock.year,
        clock.month,
        clock.day,
        clock.hour,
        clock.minute,
        clock.second,
      ),
      actualFocus: Duration(milliseconds: record.focusMillis),
      breakDuration: Duration(milliseconds: record.breakMillis),
      breaksTaken: record.breaksTaken,
      endReason: record.completed
          ? FocusSessionEndReason.completed
          : FocusSessionEndReason.stopped,
      plannedDuration: record.plannedMillis > 0
          ? Duration(milliseconds: record.plannedMillis)
          : null,
      profileName: record.profileName,
      blockedAttempts: record.blockedAttempts,
      emergencyUnlocks: record.emergencyUnlocks,
      emergencyUnlockCancels: record.emergencyUnlockCancels,
    );
  }
}

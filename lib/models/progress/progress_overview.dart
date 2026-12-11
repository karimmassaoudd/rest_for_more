import '../focus/focus_session_progress.dart';
import '../routines/routine_step.dart';
import '../routines/routine_unlock.dart';

/// Everything the Progress page shows for one day: that day's focus
/// sessions and that day's routine record, together.
///
/// Focus sessions count for the calendar day they started on; routine
/// records for their routine day (which starts at 04:00, see
/// RoutineProgressStorage.progressDay).
class ProgressDay {
  const ProgressDay({
    required this.date,
    this.sessions = const [],
    this.routines,
    this.morningUnlocks = 0,
    this.eveningUnlocks = 0,
  });

  /// Midnight at the start of the day.
  final DateTime date;

  /// Oldest first.
  final List<FocusSessionProgress> sessions;

  /// Null when nothing was saved for the routines that day.
  final RoutineDayRecord? routines;

  /// Times an emergency unlock ended the morning / evening routine early.
  final int morningUnlocks;
  final int eveningUnlocks;

  int get routineUnlocks => morningUnlocks + eveningUnlocks;

  Duration get focusTime =>
      sessions.fold(Duration.zero, (sum, session) => sum + session.actualFocus);

  int get completedSessions =>
      sessions.where((session) => session.completed).length;

  /// Every step of the morning routine was done.
  bool get morningDone =>
      _allDone(routines?.morningCompleted, routines?.morningTotal);

  /// Every step of the evening routine was done.
  bool get eveningDone =>
      _allDone(routines?.eveningCompleted, routines?.eveningTotal);

  bool get isEmpty =>
      sessions.isEmpty && routines == null && routineUnlocks == 0;

  static bool _allDone(int? completed, int? total) =>
      total != null && total > 0 && completed == total;
}

/// Monday to Sunday, with the totals for the week summary and the
/// distractions card.
class ProgressWeek {
  const ProgressWeek({required this.days});

  /// Always seven days, Monday first.
  final List<ProgressDay> days;

  DateTime get monday => days.first.date;

  Iterable<FocusSessionProgress> get _sessions =>
      days.expand((day) => day.sessions);

  Duration get focusTime =>
      days.fold(Duration.zero, (sum, day) => sum + day.focusTime);

  int get sessionCount => _sessions.length;

  int get completedSessions =>
      _sessions.where((session) => session.completed).length;

  /// Days on which the whole morning routine was done.
  int get morningsDone => days.where((day) => day.morningDone).length;

  /// Days on which the whole evening routine was done.
  int get eveningsDone => days.where((day) => day.eveningDone).length;

  /// Routines ended early with an emergency unlock this week.
  int get routineUnlocks =>
      days.fold(0, (sum, day) => sum + day.routineUnlocks);

  int get blockedAttempts =>
      _sessions.fold(0, (sum, session) => sum + session.blockedAttemptsTotal);

  /// Times "Stay focused" was chosen on the Emergency unlock screen.
  int get almostUnlocks =>
      _sessions.fold(0, (sum, session) => sum + session.emergencyUnlockCancels);

  int get emergencyUnlocks =>
      _sessions.fold(0, (sum, session) => sum + session.emergencyUnlocks);

  /// Blocked apps the user tried to open, plus times they chose
  /// "Stay focused": every moment a distraction was resisted.
  int get resistedDistractions => blockedAttempts + almostUnlocks;

  /// The apps tried most often while blocked (app id → attempts), most
  /// first, at most [limit].
  List<MapEntry<String, int>> topBlockedApps({int limit = 3}) {
    final counts = <String, int>{};
    for (final session in _sessions) {
      session.blockedAttempts.forEach((app, attempts) {
        counts[app] = (counts[app] ?? 0) + attempts;
      });
    }
    final sorted = counts.entries.toList()
      ..sort((a, b) => b.value.compareTo(a.value));
    return sorted.take(limit).toList();
  }
}

/// All saved focus sessions and routine days, grouped by day, so the
/// Progress page can ask for any day or week.
class ProgressOverview {
  ProgressOverview({
    required List<FocusSessionProgress> sessions,
    required List<RoutineDayRecord> routineDays,
    List<RoutineUnlock> routineUnlocks = const [],
  }) : _sessionsByDay = _groupByDay(sessions),
       _routinesByDay = {for (final record in routineDays) record.date: record},
       _morningUnlocks = _countByDay(routineUnlocks, 'morning'),
       _eveningUnlocks = _countByDay(routineUnlocks, 'evening');

  final Map<String, List<FocusSessionProgress>> _sessionsByDay;
  final Map<String, RoutineDayRecord> _routinesByDay;

  final Map<String, int> _morningUnlocks;
  final Map<String, int> _eveningUnlocks;

  /// The day [time] falls on.
  ProgressDay day(DateTime time) {
    final date = dateOnly(time);
    final key = dayKey(date);
    return ProgressDay(
      date: date,
      sessions: _sessionsByDay[key] ?? const [],
      routines: _routinesByDay[key],
      morningUnlocks: _morningUnlocks[key] ?? 0,
      eveningUnlocks: _eveningUnlocks[key] ?? 0,
    );
  }

  /// The Monday-to-Sunday week [time] falls in.
  ProgressWeek week(DateTime time) {
    final date = dateOnly(time);
    final monday = DateTime(date.year, date.month, date.day - date.weekday + 1);
    return ProgressWeek(
      days: [
        for (var i = 0; i < 7; i++)
          day(DateTime(monday.year, monday.month, monday.day + i)),
      ],
    );
  }

  static DateTime dateOnly(DateTime time) =>
      DateTime(time.year, time.month, time.day);

  /// "2026-12-08": the same format as RoutineDayRecord.date.
  static String dayKey(DateTime time) =>
      '${time.year.toString().padLeft(4, '0')}-'
      '${time.month.toString().padLeft(2, '0')}-'
      '${time.day.toString().padLeft(2, '0')}';

  static Map<String, List<FocusSessionProgress>> _groupByDay(
    List<FocusSessionProgress> sessions,
  ) {
    final sorted = [...sessions]
      ..sort((a, b) => a.startedAt.compareTo(b.startedAt));
    final byDay = <String, List<FocusSessionProgress>>{};
    for (final session in sorted) {
      byDay.putIfAbsent(dayKey(session.startedAt), () => []).add(session);
    }
    return byDay;
  }

  /// Routine day ("2026-12-08") → how many unlocks of [period] it had.
  static Map<String, int> _countByDay(
    List<RoutineUnlock> unlocks,
    String period,
  ) {
    final counts = <String, int>{};
    for (final unlock in unlocks) {
      if (unlock.period != period) continue;
      counts[unlock.date] = (counts[unlock.date] ?? 0) + 1;
    }
    return counts;
  }
}

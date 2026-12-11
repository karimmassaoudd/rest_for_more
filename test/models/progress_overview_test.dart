import 'package:flutter_application_rest_for_more/models/focus/focus_session_progress.dart';
import 'package:flutter_application_rest_for_more/models/progress/progress_overview.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_unlock.dart';
import 'package:flutter_test/flutter_test.dart';

FocusSessionProgress _session(
  DateTime start, {
  int minutes = 25,
  bool completed = true,
  Map<String, int> attempts = const {},
  int unlocks = 0,
  int cancels = 0,
}) => FocusSessionProgress(
  startedAt: start,
  actualFocus: Duration(minutes: minutes),
  breakDuration: Duration.zero,
  breaksTaken: 0,
  endReason: completed
      ? FocusSessionEndReason.completed
      : FocusSessionEndReason.stopped,
  blockedAttempts: attempts,
  emergencyUnlocks: unlocks,
  emergencyUnlockCancels: cancels,
);

/// Morning has 5 steps, evening 4.
RoutineDayRecord _routines(String date, {int morning = 0, int evening = 0}) =>
    RoutineDayRecord(
      date: date,
      morningCompleted: morning,
      morningTotal: 5,
      eveningCompleted: evening,
      eveningTotal: 4,
    );

void main() {
  // The week of Monday 7 to Sunday 13 December 2026.
  final overview = ProgressOverview(
    sessions: [
      _session(
        DateTime(2026, 12, 8, 14),
        minutes: 40,
        completed: false,
        attempts: {'insta': 3},
        cancels: 1,
      ),
      _session(DateTime(2026, 12, 8, 9), attempts: {'insta': 2, 'yt': 4}),
      _session(
        DateTime(2026, 12, 11, 16),
        minutes: 35,
        completed: false,
        unlocks: 1,
      ),
      _session(DateTime(2026, 12, 14, 9)), // next week
    ],
    routineDays: [
      _routines('2026-12-07', morning: 5, evening: 4),
      _routines('2026-12-08', morning: 4),
      _routines('2026-12-09', morning: 5),
    ],
  );

  test('a day has its sessions, oldest first, and its routines', () {
    final day = overview.day(DateTime(2026, 12, 8, 20));

    expect(day.date, DateTime(2026, 12, 8));
    expect(day.sessions.map((s) => s.startedAt.hour), [9, 14]);
    expect(day.focusTime, const Duration(minutes: 65));
    expect(day.completedSessions, 1);
    expect(day.routines!.morningCompleted, 4);
    expect(day.morningDone, isFalse);
  });

  test('a day without sessions or routines is empty', () {
    final day = overview.day(DateTime(2026, 12, 10));
    expect(day.isEmpty, isTrue);
    expect(day.focusTime, Duration.zero);
  });

  test('a week runs Monday to Sunday, from any of its days', () {
    final week = overview.week(DateTime(2026, 12, 10));
    expect(week.monday, DateTime(2026, 12, 7));
    expect(week.days, hasLength(7));
    expect(week.days.last.date, DateTime(2026, 12, 13));
  });

  test('week totals combine focus and routines', () {
    final week = overview.week(DateTime(2026, 12, 8));

    expect(week.focusTime, const Duration(minutes: 100));
    expect(week.sessionCount, 3);
    expect(week.completedSessions, 1);
    expect(week.morningsDone, 2);
    expect(week.eveningsDone, 1);
    expect(week.blockedAttempts, 9);
    expect(week.almostUnlocks, 1);
    expect(week.emergencyUnlocks, 1);
    expect(week.resistedDistractions, 10);
  });

  test('most tried apps come first', () {
    final top = overview.week(DateTime(2026, 12, 8)).topBlockedApps();
    expect(
      [for (final app in top) '${app.key}:${app.value}'],
      ['insta:5', 'yt:4'],
    );
  });

  test('routine emergency unlocks count for their routine day', () {
    final overview = ProgressOverview(
      sessions: const [],
      routineDays: const [],
      routineUnlocks: const [
        RoutineUnlock(date: '2026-12-08', period: 'morning'),
        RoutineUnlock(date: '2026-12-08', period: 'evening'),
        RoutineUnlock(date: '2026-12-10', period: 'evening'),
      ],
    );
    final tuesday = overview.day(DateTime(2026, 12, 8, 15));
    expect(tuesday.morningUnlocks, 1);
    expect(tuesday.eveningUnlocks, 1);
    expect(tuesday.isEmpty, isFalse);
    expect(overview.week(DateTime(2026, 12, 8)).routineUnlocks, 3);
  });
}

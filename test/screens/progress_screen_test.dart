import 'package:flutter/material.dart';
import 'package:flutter_application_rest_for_more/models/focus/focus_session_progress.dart';
import 'package:flutter_application_rest_for_more/models/progress/progress_overview.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_unlock.dart';
import 'package:flutter_application_rest_for_more/screens/progress/routine_history_screen.dart';
import 'package:flutter_application_rest_for_more/services/focus/focus_progress_repository.dart';
import 'package:flutter_application_rest_for_more/services/routines/routine_progress_storage.dart';
import 'package:flutter_application_rest_for_more/services/routines/routine_unlock_history.dart';
import 'package:flutter_application_rest_for_more/theme/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';

class _FakeFocusRepository implements FocusProgressRepository {
  _FakeFocusRepository(this.sessions);

  final List<FocusSessionProgress> sessions;

  @override
  Future<List<FocusSessionProgress>> loadSessions() async => sessions;
}

class _FakeRoutineStorage extends RoutineProgressStorage {
  _FakeRoutineStorage(this.days);

  final List<RoutineDayRecord> days;

  @override
  Future<List<RoutineDayRecord>> loadHistory() async => days;
}

class _FakeUnlockHistory extends RoutineUnlockHistory {
  _FakeUnlockHistory(this.unlocks);

  final List<RoutineUnlock> unlocks;

  @override
  Future<List<RoutineUnlock>> loadAll() async => unlocks;
}

void main() {
  /// Today: one Read session (3 blocked attempts, 1 almost-unlock),
  /// 2 of 3 morning steps done, and 1 morning emergency unlock.
  Future<void> pumpProgress(WidgetTester tester) async {
    final today = ProgressOverview.dateOnly(DateTime.now());
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: RoutineHistoryScreen(
          focusRepository: _FakeFocusRepository([
            FocusSessionProgress(
              startedAt: today,
              actualFocus: const Duration(minutes: 25),
              breakDuration: Duration.zero,
              breaksTaken: 0,
              endReason: FocusSessionEndReason.completed,
              profileName: 'Read',
              blockedAttempts: const {'com.instagram.android': 3},
              emergencyUnlockCancels: 1,
            ),
          ]),
          storage: _FakeRoutineStorage([
            RoutineDayRecord(
              date: ProgressOverview.dayKey(today),
              morningCompleted: 2,
              morningTotal: 3,
              eveningCompleted: 0,
              eveningTotal: 0,
              morningSteps: const [
                RoutineStepResult(title: 'Water', done: true),
                RoutineStepResult(title: 'Stretch', done: true),
                RoutineStepResult(title: 'Journal', done: false),
              ],
            ),
          ]),
          unlockHistory: _FakeUnlockHistory([
            RoutineUnlock(
              date: ProgressOverview.dayKey(today),
              period: 'morning',
            ),
          ]),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  testWidgets('today shows routines and focus sessions together', (
    tester,
  ) async {
    await pumpProgress(tester);

    expect(find.text('This week'), findsOneWidget);
    expect(find.text('Today'), findsOneWidget);
    expect(find.text('Resisted distractions 4×'), findsOneWidget);
    expect(find.text('2/3'), findsOneWidget);
    expect(find.text('Journal'), findsOneWidget);
    expect(find.text('Read'), findsOneWidget);
    expect(
      find.text('Morning routine ended with an emergency unlock'),
      findsOneWidget,
    );
    expect(find.text('Routines ended early 1×'), findsOneWidget);
  });
}

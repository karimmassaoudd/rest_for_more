import 'package:flutter_application_rest_for_more/models/focus/focus_session_progress.dart';
import 'package:flutter_application_rest_for_more/models/focus/focus_session_record.dart';
import 'package:flutter_application_rest_for_more/services/focus/focus_progress_repository.dart';
import 'package:flutter_application_rest_for_more/services/focus/focus_session_history.dart';
import 'package:flutter_test/flutter_test.dart';

/// 08:00 UTC, started in UTC+1 (09:00 on the clock), 30 minutes long
/// with a 5 minute break.
FocusSessionRecord _record({
  SessionEndReason endReason = SessionEndReason.timeUp,
}) => FocusSessionRecord(
  startedAt: DateTime.utc(2026, 11, 28, 8),
  endedAt: DateTime.utc(2026, 11, 28, 8, 30),
  utcOffsetMinutes: 60,
  profileId: 'read',
  profileName: 'Read',
  plannedMillis: 25 * 60000,
  breakMillis: 5 * 60000,
  breaksTaken: 1,
  breaksAllowed: 1,
  blockedApps: const [],
  blockedAttempts: const {'com.instagram.android': 3},
  emergencyUnlockCancels: 1,
  endReason: endReason,
);

class _FakeHistory extends FocusSessionHistory {
  const _FakeHistory(this.records);

  final List<FocusSessionRecord> records;

  @override
  Future<List<FocusSessionRecord>> loadAll() async => records;
}

void main() {
  test('a saved session becomes a Progress session', () {
    final session = SavedFocusProgressRepository.fromRecord(_record());

    expect(session.startedAt, DateTime(2026, 11, 28, 9));
    expect(session.actualFocus, const Duration(minutes: 25));
    expect(session.breakDuration, const Duration(minutes: 5));
    expect(session.breaksTaken, 1);
    expect(session.plannedDuration, const Duration(minutes: 25));
    expect(session.profileName, 'Read');
    expect(session.completed, isTrue);
    expect(session.blockedAttempts, {'com.instagram.android': 3});
    expect(session.blockedAttemptsTotal, 3);
    expect(session.emergencyUnlockCancels, 1);
    expect(session.emergencyUnlocks, 0);
  });

  test('stopped early and emergency unlock both count as stopped', () {
    for (final reason in [
      SessionEndReason.stopped,
      SessionEndReason.emergencyUnlock,
    ]) {
      final session = SavedFocusProgressRepository.fromRecord(
        _record(endReason: reason),
      );
      expect(session.endReason, FocusSessionEndReason.stopped);
    }
  });

  test('loads every session from the history', () async {
    final repository = SavedFocusProgressRepository(
      history: _FakeHistory([_record(), _record()]),
    );
    expect(await repository.loadSessions(), hasLength(2));
  });
}

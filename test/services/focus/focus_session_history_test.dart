import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_rest_for_more/models/focus/focus_session_record.dart';
import 'package:flutter_application_rest_for_more/services/data_layer/data_saver.dart'
    as data_saver;
import 'package:flutter_application_rest_for_more/services/focus/focus_session_history.dart';
import 'package:flutter_application_rest_for_more/services/focus/session_store.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// A finished session, [minutes] of focus plus [breakMinutes] of break.
FocusSessionRecord _record({
  required DateTime start,
  int minutes = 25,
  int breakMinutes = 0,
  SessionEndReason endReason = SessionEndReason.timeUp,
}) => FocusSessionRecord(
  startedAt: start,
  endedAt: start.add(Duration(minutes: minutes + breakMinutes)),
  utcOffsetMinutes: 60,
  profileId: 'work',
  profileName: 'Focus',
  plannedMillis: minutes * 60000,
  breakMillis: breakMinutes * 60000,
  breaksTaken: breakMinutes > 0 ? 1 : 0,
  breaksAllowed: 1,
  blockedApps: const ['com.instagram.android', 'com.google.android.youtube'],
  alwaysAvailableApps: const ['com.whatsapp'],
  emergencyUnlockCancels: 1,
  blockedAttempts: const {'com.instagram.android': 3},
  endReason: endReason,
);

/// A running session as SessionStore saves it: started [startedAgo] ago,
/// ending [endsIn] from now (negative = already over), with an optional
/// break of [breakLength] that ends [breakEndsIn] from now.
Map<String, Object> _runningSession({
  required Duration startedAgo,
  required Duration endsIn,
  Duration breakLength = Duration.zero,
  Duration? breakEndsIn,
}) {
  final now = DateTime.now().millisecondsSinceEpoch;
  return {
    'sessionStartMillis': now - startedAgo.inMilliseconds,
    'sessionEndTimeMillis': now + endsIn.inMilliseconds,
    'sessionPlannedMillis': (startedAgo + endsIn - breakLength).inMilliseconds,
    'sessionProfileId': 'read',
    'sessionProfileName': 'Read',
    'sessionPausesUsed': breakLength > Duration.zero ? 1 : 0,
    'sessionPausesAllowed': 1,
    'sessionBreakMillis': breakLength.inMilliseconds,
    if (breakEndsIn != null)
      'sessionBreakEndMillis': now + breakEndsIn.inMilliseconds,
    'sessionUtcOffsetMinutes': 60,
    'sessionBlockedApps': <String>['com.google.android.youtube'],
    'sessionAlwaysAvailableApps': <String>['com.whatsapp'],
  };
}

void main() {
  late Directory saveDirectory;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    saveDirectory = await Directory.systemTemp.createTemp(
      'focus_history_test_',
    );
    data_saver.testSaveDirectory = saveDirectory;
  });

  tearDown(() => saveDirectory.delete(recursive: true));
  const history = FocusSessionHistory();

  group('FocusSessionRecord', () {
    test('JSON round trip keeps every field', () {
      final record = _record(start: DateTime(2026, 11, 28, 9), breakMinutes: 5);
      final copy = FocusSessionRecord.fromJson(
        jsonDecode(jsonEncode(record.toJson())) as Map<String, dynamic>,
      );
      expect(jsonEncode(copy.toJson()), jsonEncode(record.toJson()));
    });

    test('old entries without the newer fields still load', () {
      final record = FocusSessionRecord.fromJson({
        'startedAt': DateTime(2026, 11, 28, 9).millisecondsSinceEpoch,
        'endedAt': DateTime(2026, 11, 28, 9, 25).millisecondsSinceEpoch,
      });
      expect(record.emergencyUnlocks, 0);
      expect(record.blockedAttempts, isEmpty);
      expect(record.blockedApps, isEmpty);
      expect(record.alwaysAvailableApps, isEmpty);
      expect(record.emergencyUnlockCancels, 0);
      expect(record.endReason, SessionEndReason.stopped);
    });

    test('focus time leaves out breaks and is never negative', () {
      final record = _record(start: DateTime(2026, 11, 28, 9), breakMinutes: 5);
      expect(record.focusMillis, 25 * 60000);
      expect(record.completed, isTrue);
      expect(record.blockedAppCount, 2);

      final broken = FocusSessionRecord.fromJson({
        'startedAt': 0,
        'endedAt': 1000,
        'breakMillis': 5000,
      });
      expect(broken.focusMillis, 0);
    });

    test('the calendar day uses the time zone the session started in', () {
      final lateEvening = FocusSessionRecord.fromJson({
        'startedAt': DateTime.utc(2026, 11, 28, 23, 30).millisecondsSinceEpoch,
        'endedAt': DateTime.utc(2026, 11, 28, 23, 55).millisecondsSinceEpoch,
        'utcOffsetMinutes': 60,
      });
      expect(lateEvening.startDay, DateTime(2026, 11, 29));
    });
  });

  group('FocusSessionHistory', () {
    test('loads all sessions, oldest first', () async {
      await history.add(_record(start: DateTime(2026, 11, 28, 15)));
      await history.add(_record(start: DateTime(2026, 11, 28, 9)));
      final all = await history.loadAll();
      expect(all.map((r) => r.startedAt.hour), [9, 15]);
    });

    test('saving the same session twice keeps one entry', () async {
      final start = DateTime(2026, 11, 28, 9);
      await history.add(
        _record(start: start, endReason: SessionEndReason.stopped),
      );
      await history.add(_record(start: start));
      final all = await history.loadAll();
      expect(all, hasLength(1));
      expect(all.single.endReason, SessionEndReason.timeUp);
    });

    test('loadBetween returns only sessions in the range', () async {
      await history.add(_record(start: DateTime(2026, 11, 27, 9)));
      await history.add(_record(start: DateTime(2026, 11, 28, 9)));
      await history.add(_record(start: DateTime(2026, 11, 29, 9)));
      final day = await history.loadBetween(
        DateTime(2026, 11, 28),
        DateTime(2026, 11, 29),
      );
      expect(day.map((r) => r.startedAt.day), [28]);
    });

    test('a broken entry is skipped, the rest still loads', () async {
      final good = jsonEncode(
        _record(start: DateTime(2026, 11, 28, 9)).toJson(),
      );
      SharedPreferences.setMockInitialValues({
        'focus_session_history_v1': <String>['not json', good],
      });
      expect(await history.loadAll(), hasLength(1));
    });

    test('sessions are saved in the save file', () async {
      await history.add(_record(start: DateTime(2026, 11, 28, 9)));

      final saveData = jsonDecode(
        await File(
          '${saveDirectory.path}${Platform.pathSeparator}LocalSaveFile.json',
        ).readAsString(),
      ) as Map<String, dynamic>;
      expect(saveData[FocusSessionHistory.saveKey], hasLength(1));
    });

    test(
      'an old history in SharedPreferences moves to the save file once',
      () async {
        SharedPreferences.setMockInitialValues({
          'focus_session_history_v1': <String>[
            jsonEncode(_record(start: DateTime(2026, 11, 27, 9)).toJson()),
          ],
        });

        expect(await history.loadAll(), hasLength(1));
        final prefs = await SharedPreferences.getInstance();
        expect(prefs.getStringList('focus_session_history_v1'), isNull);

        await history.add(_record(start: DateTime(2026, 11, 28, 9)));
        expect(await history.loadAll(), hasLength(2));
      },
    );

    test('a broken entry in the save file is skipped', () async {
      await File(
        '${saveDirectory.path}${Platform.pathSeparator}LocalSaveFile.json',
      ).writeAsString(
        jsonEncode({
          FocusSessionHistory.saveKey: [
            'nope',
            _record(start: DateTime(2026, 11, 28, 9)).toJson(),
          ],
        }),
      );
      expect(await history.loadAll(), hasLength(1));
    });
  });

  group('SessionStore.clear saves the session', () {
    test('time up while the app was closed: ends at the planned end', () async {
      final saved = _runningSession(
        startedAgo: const Duration(minutes: 10),
        endsIn: const Duration(minutes: -5),
      );
      SharedPreferences.setMockInitialValues(saved);
      await SessionStore().clear();

      final record = (await history.loadAll()).single;
      expect(record.endReason, SessionEndReason.timeUp);
      expect(
        record.endedAt.millisecondsSinceEpoch,
        saved['sessionEndTimeMillis'],
      );
      expect(record.focusMillis, 5 * 60000);
      expect(record.profileName, 'Read');
      expect(record.blockedApps, ['com.google.android.youtube']);
      expect(record.alwaysAvailableApps, ['com.whatsapp']);
      expect(record.utcOffsetMinutes, 60);
    });

    test('stopped early', () async {
      SharedPreferences.setMockInitialValues(
        _runningSession(
          startedAgo: const Duration(minutes: 2),
          endsIn: const Duration(minutes: 3),
        ),
      );
      await SessionStore().clear();

      final record = (await history.loadAll()).single;
      expect(record.endReason, SessionEndReason.stopped);
      expect(record.focusMillis, closeTo(2 * 60000, 1000));
    });

    test('a finished break counts fully and is not focus time', () async {
      SharedPreferences.setMockInitialValues(
        _runningSession(
          startedAgo: const Duration(minutes: 10),
          endsIn: const Duration(minutes: 5),
          breakLength: const Duration(minutes: 5),
          breakEndsIn: const Duration(minutes: -3),
        ),
      );
      await SessionStore().clear();

      final record = (await history.loadAll()).single;
      expect(record.breakMillis, 5 * 60000);
      expect(record.breaksTaken, 1);
      expect(record.focusMillis, closeTo(5 * 60000, 1000));
    });

    test('ended during a break: only the part that passed counts', () async {
      SharedPreferences.setMockInitialValues(
        _runningSession(
          startedAgo: const Duration(minutes: 10),
          endsIn: const Duration(minutes: 20),
          breakLength: const Duration(minutes: 5),
          breakEndsIn: const Duration(minutes: 3),
        ),
      );
      await SessionStore().clear();

      final record = (await history.loadAll()).single;
      expect(record.breakMillis, closeTo(2 * 60000, 1000));
    });

    test('clearing twice saves one entry and forgets the session', () async {
      SharedPreferences.setMockInitialValues(
        _runningSession(
          startedAgo: const Duration(minutes: 2),
          endsIn: const Duration(minutes: 3),
        ),
      );
      final store = SessionStore();
      await store.clear();
      await store.clear();

      expect(await history.loadAll(), hasLength(1));
      expect(await store.endAt(), isNull);
    });

    test('nothing is saved when no session was started', () async {
      await SessionStore().clear();
      expect(await history.loadAll(), isEmpty);
    });

    test('a session that failed to start is not saved', () async {
      // start() saves the end time first and the start time only after
      // blocking worked; without a start time there's nothing to save.
      SharedPreferences.setMockInitialValues({
        'sessionEndTimeMillis': DateTime.now().millisecondsSinceEpoch + 60000,
      });
      await SessionStore().clear();
      expect(await history.loadAll(), isEmpty);
    });

    test('emergency unlock: ends at the unlock time', () async {
      final saved = _runningSession(
        startedAgo: const Duration(minutes: 10),
        endsIn: const Duration(minutes: 15),
      );
      final unlockedAt = DateTime.now().millisecondsSinceEpoch - 2 * 60000;
      saved
        ..remove('sessionEndTimeMillis')
        ..['sessionEmergencyUnlockMillis'] = unlockedAt
        ..['sessionEmergencyCancels'] = 2;
      SharedPreferences.setMockInitialValues(saved);
      final store = SessionStore();
      expect(await store.hasExpired(), isTrue);
      expect(await store.isActive(), isFalse);
      await store.clear();

      final record = (await history.loadAll()).single;
      expect(record.endReason, SessionEndReason.emergencyUnlock);
      expect(record.endedAt.millisecondsSinceEpoch, unlockedAt);
      expect(record.focusMillis, closeTo(8 * 60000, 1000));
      expect(record.emergencyUnlocks, 1);
      expect(record.emergencyUnlockCancels, 2);
      expect(record.completed, isFalse);
    });

    test('Stay focused taps are saved with a normal stop', () async {
      final saved = _runningSession(
        startedAgo: const Duration(minutes: 5),
        endsIn: const Duration(minutes: 20),
      );
      saved['sessionEmergencyCancels'] = 1;
      SharedPreferences.setMockInitialValues(saved);
      await SessionStore().clear();

      final record = (await history.loadAll()).single;
      expect(record.endReason, SessionEndReason.stopped);
      expect(record.emergencyUnlocks, 0);
      expect(record.emergencyUnlockCancels, 1);
    });

    test('a new session starts without old emergency data', () async {
      SharedPreferences.setMockInitialValues({
        'sessionEmergencyCancels': 3,
        'sessionEmergencyUnlockMillis': 1,
        'sessionBlockedAttempts': '{"x":1}',
      });
      await SessionStore().setStartInfo(
        startedAt: DateTime.now(),
        plannedMillis: 60000,
      );
      final prefs = await SharedPreferences.getInstance();
      expect(prefs.getInt('sessionEmergencyCancels'), isNull);
      expect(prefs.getInt('sessionEmergencyUnlockMillis'), isNull);
      expect(prefs.getString('sessionBlockedAttempts'), isNull);
    });

    test('blocked-app attempts are saved per app', () async {
      final saved = _runningSession(
        startedAgo: const Duration(minutes: 5),
        endsIn: const Duration(minutes: 20),
      );
      saved['sessionBlockedAttempts'] =
          '{"com.instagram.android":4,"com.google.android.youtube":2}';
      SharedPreferences.setMockInitialValues(saved);
      await SessionStore().clear();

      final record = (await history.loadAll()).single;
      expect(record.blockedAttempts, {
        'com.instagram.android': 4,
        'com.google.android.youtube': 2,
      });
      expect(record.blockedAttemptsTotal, 6);
    });

    test('unreadable attempts count as none', () async {
      final saved = _runningSession(
        startedAgo: const Duration(minutes: 5),
        endsIn: const Duration(minutes: 20),
      );
      saved['sessionBlockedAttempts'] = '{broken';
      SharedPreferences.setMockInitialValues(saved);
      await SessionStore().clear();

      expect((await history.loadAll()).single.blockedAttempts, isEmpty);
    });
  });
}

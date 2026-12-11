import 'dart:io';

import 'package:flutter_application_rest_for_more/services/data_layer/data_saver.dart'
    as data_saver;
import 'package:flutter_application_rest_for_more/services/routines/routine_unlock_history.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const history = RoutineUnlockHistory();

  setUp(() async {
    data_saver.testSaveDirectory = await Directory.systemTemp.createTemp(
      'routine_unlocks_',
    );
    SharedPreferences.setMockInitialValues({});
  });

  test('the block screen note is saved once, on the routine day', () async {
    // 02:30 still counts for the day before: routine days start at 04:00.
    final at = DateTime(2026, 12, 11, 2, 30);
    SharedPreferences.setMockInitialValues({
      RoutineUnlockHistory.noteKey:
          '{"period":"evening","at":${at.millisecondsSinceEpoch}}',
    });

    await history.recordPendingUnlock();
    await history.recordPendingUnlock(); // the note is gone: no second one

    final unlocks = await history.loadAll();
    expect(unlocks, hasLength(1));
    expect(unlocks.single.period, 'evening');
    expect(unlocks.single.date, '2026-12-10');
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(RoutineUnlockHistory.noteKey), isNull);
  });

  test('no note: nothing is saved', () async {
    await history.recordPendingUnlock();
    expect(await history.loadAll(), isEmpty);
  });

  test('an unreadable note is dropped', () async {
    SharedPreferences.setMockInitialValues({
      RoutineUnlockHistory.noteKey: 'not json',
    });
    await history.recordPendingUnlock();
    expect(await history.loadAll(), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString(RoutineUnlockHistory.noteKey), isNull);
  });
}

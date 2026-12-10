import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/services/data_layer/data_saver.dart'
    as data_saver;
import 'package:flutter_application_rest_for_more/services/routines/routine_progress_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory saveDirectory;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    saveDirectory = await Directory.systemTemp.createTemp(
      'routine_progress_test_',
    );
    data_saver.testSaveDirectory = saveDirectory;
  });

  tearDown(() => saveDirectory.delete(recursive: true));
  const storage = RoutineProgressStorage();

  test('daily history records counts and which steps were done', () async {
    await storage.saveToday(
      morningSteps: const [
        RoutineStep(
          title: 'Water',
          time: '07:00',
          duration: '5 min',
          isCompleted: true,
        ),
        RoutineStep(title: 'Stretch', time: '07:05', duration: '10 min'),
      ],
      eveningSteps: const [
        RoutineStep(title: 'Read', time: '21:00', duration: '10 min'),
      ],
      now: DateTime(2026, 11, 15, 9),
    );
    final record = (await storage.loadHistory()).single;
    expect(record.date, '2026-11-15');
    expect(record.morningProgress, 0.5);
    expect(record.eveningProgress, 0);
    expect(
      [for (final step in record.morningSteps) '${step.title}:${step.done}'],
      ['Water:true', 'Stretch:false'],
    );
  });

  test('a routine day starts at 04:00', () {
    expect(storage.progressDay(DateTime(2026, 11, 16, 1, 30)), '2026-11-15');
    expect(storage.progressDay(DateTime(2026, 11, 16, 4)), '2026-11-16');
  });

  test('ticks are saved with their day and can be cleared', () async {
    await storage.saveCompletedTasks(RoutinePeriod.morning, const [
      RoutineStep(
        title: 'Water',
        time: '07:00',
        duration: '5 min',
        isCompleted: true,
      ),
    ], now: DateTime(2026, 11, 15, 8));
    expect(await storage.savedDay(), '2026-11-15');
    expect(await storage.loadCompletedTasks(RoutinePeriod.morning), {'Water'});

    await storage.clearTicks(now: DateTime(2026, 11, 16, 8));
    expect(await storage.loadCompletedTasks(RoutinePeriod.morning), isNull);
    expect(await storage.savedDay(), '2026-11-16');
  });

  test('old history records without step lists still load', () async {
    SharedPreferences.setMockInitialValues({
      'routine_history_v1':
          '[{"date":"2026-11-10","morningCompleted":2,"morningTotal":5,'
          '"eveningCompleted":0,"eveningTotal":5}]',
    });
    final record = (await storage.loadHistory()).single;
    expect(record.morningCompleted, 2);
    expect(record.morningSteps, isEmpty);
  });

  test('03:59 still belongs to the day before', () {
    expect(storage.progressDay(DateTime(2026, 11, 16, 3, 59)), '2026-11-15');
  });

  test('the history is kept in the save file', () async {
    await storage.saveToday(
      morningSteps: const [
        RoutineStep(
          title: 'Water',
          time: '07:00',
          duration: '5 min',
          isCompleted: true,
        ),
      ],
      eveningSteps: const [],
      now: DateTime(2026, 11, 15, 9),
    );

    final saveData = jsonDecode(
      await File(
        '${saveDirectory.path}${Platform.pathSeparator}LocalSaveFile.json',
      ).readAsString(),
    ) as Map<String, dynamic>;
    expect(saveData[RoutineProgressStorage.historySaveKey], hasLength(1));
  });

  test('saving the same day twice keeps one record', () async {
    final day = DateTime(2026, 11, 15, 9);
    const notDone = RoutineStep(
      title: 'Water',
      time: '07:00',
      duration: '5 min',
    );
    await storage.saveToday(
      morningSteps: const [notDone],
      eveningSteps: const [],
      now: day,
    );
    await storage.saveToday(
      morningSteps: [notDone.copyWith(isCompleted: true)],
      eveningSteps: const [],
      now: day,
    );

    final record = (await storage.loadHistory()).single;
    expect(record.morningCompleted, 1);
  });

  test(
    'an old history in SharedPreferences moves to the save file once',
    () async {
      SharedPreferences.setMockInitialValues({
        'routine_history_v1':
            '[{"date":"2026-11-10","morningCompleted":2,"morningTotal":5,'
            '"eveningCompleted":0,"eveningTotal":5}]',
      });

      expect(await storage.loadHistory(), hasLength(1));
      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('routine_history_v1'), isNull);

      await storage.saveToday(
        morningSteps: const [],
        eveningSteps: const [],
        now: DateTime(2026, 11, 11, 9),
      );
      expect(await storage.loadHistory(), hasLength(2));
    },
  );
}

import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/services/routines/routine_steps_storage.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    tempDirectory = await Directory.systemTemp.createTemp(
      'routine_steps_storage_test_',
    );
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  test('morning and evening steps persist independently', () async {
    final morningStorage = RoutineStepsStorage(
      period: RoutinePeriod.morning,
      directory: tempDirectory,
    );
    final eveningStorage = RoutineStepsStorage(
      period: RoutinePeriod.evening,
      directory: tempDirectory,
    );
    const morningSteps = [
      RoutineStep(
        title: 'Drink water',
        time: '7:00 AM',
        duration: '5 min',
        isCompleted: true,
      ),
    ];
    const eveningSteps = [
      RoutineStep(title: 'Read', time: '9:00 PM', duration: '10 min'),
    ];

    await morningStorage.saveRoutineSteps(morningSteps);
    await eveningStorage.saveRoutineSteps(eveningSteps);

    expect(
      (await morningStorage.loadRoutineSteps()).map((step) => step.toJson()),
      [for (final step in morningSteps) step.toJson()],
    );
    expect(
      (await eveningStorage.loadRoutineSteps()).map((step) => step.toJson()),
      [for (final step in eveningSteps) step.toJson()],
    );
  });

  test('evening steps load the old activity JSON format', () async {
    SharedPreferences.setMockInitialValues({
      'routine_evening_activities_v1': jsonEncode([
        {
          'name': 'Prepare tomorrow',
          'time': '21:00',
          'duration': '10 min',
          'iconCodePoint': 123,
        },
      ]),
    });
    final storage = RoutineStepsStorage(
      period: RoutinePeriod.evening,
      directory: tempDirectory,
    );

    final restored = await storage.loadRoutineSteps();

    expect(restored.single.title, 'Prepare tomorrow');
    expect(restored.single.time, '21:00');
    expect(restored.single.isCompleted, isFalse);
    expect(
      (await SharedPreferences.getInstance()).getString(
        'routine_evening_activities_v1',
      ),
      isNull,
    );
    expect((await storage.loadRoutineSteps()).single.title, 'Prepare tomorrow');
  });

  test('legacy file data migrates to the evening routine entry', () async {
    final file = File(
      '${tempDirectory.path}${Platform.pathSeparator}LocalSaveFile.json',
    );
    await file.writeAsString(
      jsonEncode([
        {'name': 'Read', 'time': '9:00 PM', 'duration': '10 min', 'icon': 456},
      ]),
    );
    final eveningStorage = RoutineStepsStorage(
      period: RoutinePeriod.evening,
      directory: tempDirectory,
    );
    final morningStorage = RoutineStepsStorage(
      period: RoutinePeriod.morning,
      directory: tempDirectory,
    );

    expect((await eveningStorage.loadRoutineSteps()).single.title, 'Read');
    expect(await morningStorage.loadRoutineSteps(), isEmpty);

    await morningStorage.saveRoutineSteps(const []);

    expect(await morningStorage.loadRoutineSteps(), isEmpty);
    expect((await eveningStorage.loadRoutineSteps()).single.title, 'Read');
  });

  test('rise time and bedtime are stored separately', () async {
    final morningStorage = RoutineStepsStorage(
      period: RoutinePeriod.morning,
      directory: tempDirectory,
    );
    final eveningStorage = RoutineStepsStorage(
      period: RoutinePeriod.evening,
      directory: tempDirectory,
    );

    await morningStorage.saveScheduleTime('07:15');
    await eveningStorage.saveScheduleTime('23:00');

    expect(await morningStorage.loadScheduleTime(), '07:15');
    expect(await eveningStorage.loadScheduleTime(), '23:00');

    final saveData = jsonDecode(
      await File(
        '${tempDirectory.path}${Platform.pathSeparator}LocalSaveFile.json',
      ).readAsString(),
    ) as Map<String, dynamic>;
    expect(saveData['riseTime'], '07:15');
    expect(saveData['sleepTime'], '23:00');
    expect(saveData.containsKey('morning'), isFalse);
    expect(saveData.containsKey('evening'), isFalse);
  });

  test(
    'schedule times migrate from SharedPreferences to the save file',
    () async {
      SharedPreferences.setMockInitialValues({
        'routine_rise_time_v1': '06:45',
        'routine_sleep_time': '22:15',
      });
      final morningStorage = RoutineStepsStorage(
        period: RoutinePeriod.morning,
        directory: tempDirectory,
      );
      final eveningStorage = RoutineStepsStorage(
        period: RoutinePeriod.evening,
        directory: tempDirectory,
      );

      expect(await morningStorage.loadScheduleTime(), '06:45');
      expect(await eveningStorage.loadScheduleTime(), '22:15');

      final preferences = await SharedPreferences.getInstance();
      expect(preferences.getString('routine_rise_time_v1'), isNull);
      expect(preferences.getString('routine_sleep_time'), isNull);

      final saveData = jsonDecode(
        await File(
          '${tempDirectory.path}${Platform.pathSeparator}LocalSaveFile.json',
        ).readAsString(),
      ) as Map<String, dynamic>;
      expect(saveData['riseTime'], '06:45');
      expect(saveData['sleepTime'], '22:15');
    },
  );
}

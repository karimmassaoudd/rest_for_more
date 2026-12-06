import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/services/routines/routine_steps_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  test('morning and evening steps persist independently', () async {
    const morningStorage = RoutineStepsStorage(period: RoutinePeriod.morning);
    const eveningStorage = RoutineStepsStorage(period: RoutinePeriod.evening);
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
    const storage = RoutineStepsStorage(period: RoutinePeriod.evening);

    final restored = await storage.loadRoutineSteps();

    expect(restored.single.title, 'Prepare tomorrow');
    expect(restored.single.time, '21:00');
    expect(restored.single.isCompleted, isFalse);
  });

  test('rise time and bedtime are stored separately', () async {
    const morningStorage = RoutineStepsStorage(period: RoutinePeriod.morning);
    const eveningStorage = RoutineStepsStorage(period: RoutinePeriod.evening);

    await morningStorage.saveScheduleTime('07:15');
    await eveningStorage.saveScheduleTime('23:00');

    expect(await morningStorage.loadScheduleTime(), '07:15');
    expect(await eveningStorage.loadScheduleTime(), '23:00');
  });
}

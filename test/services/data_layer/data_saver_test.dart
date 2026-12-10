import 'dart:convert';
import 'dart:io';

import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart'
    show RoutinePeriod, RoutineStep;
import 'package:flutter_application_rest_for_more/services/data_layer/data_saver.dart'
    as data_saver;
import 'package:flutter_test/flutter_test.dart';

void main() {
  late Directory tempDirectory;

  setUp(() async {
    tempDirectory = await Directory.systemTemp.createTemp('data_saver_test_');
  });

  tearDown(() async {
    await tempDirectory.delete(recursive: true);
  });

  test(
    'saveRoutineSteps writes steps that loadRoutineSteps can restore',
    () async {
      const steps = [
        RoutineStep(
          title: 'Read',
          time: '9:00 PM',
          duration: '20 min',
          isCompleted: true,
        ),
        RoutineStep(
          title: 'Prepare for bed',
          time: '9:30 PM',
          duration: '10 min',
        ),
      ];

      await data_saver.saveRoutineSteps(
        steps,
        period: RoutinePeriod.evening,
        directory: Directory('${tempDirectory.path}${Platform.pathSeparator}'),
      );
      final loadedSteps = await data_saver.loadRoutineSteps(
        period: RoutinePeriod.evening,
        directory: Directory('${tempDirectory.path}${Platform.pathSeparator}'),
      );

      expect(loadedSteps!.map((step) => step.toJson()).toList(), [
        for (final step in steps) step.toJson(),
      ]);
    },
  );

  test('loadRoutineSteps returns null when the file does not exist', () async {
    expect(
      await data_saver.loadRoutineSteps(
        period: RoutinePeriod.morning,
        directory: tempDirectory,
      ),
      isNull,
    );
  });

  test(
    'loadRoutineSteps reads data saved with the old activity name key',
    () async {
      final file = File(
        '${tempDirectory.path}${Platform.pathSeparator}LocalSaveFile.json',
      );
      await file.writeAsString(
        jsonEncode([
          {
            'name': 'Read',
            'time': '9:00 PM',
            'duration': '20 min',
            'icon': 123,
          },
        ]),
      );

      final steps = await data_saver.loadRoutineSteps(
        period: RoutinePeriod.evening,
        directory: tempDirectory,
      );

      expect(steps!.map((step) => step.toJson()).toList(), [
        {
          'title': 'Read',
          'time': '9:00 PM',
          'duration': '20 min',
          'isCompleted': false,
        },
      ]);
    },
  );

  test('saving one period preserves the other period', () async {
    const morningSteps = [
      RoutineStep(title: 'Wake up', time: '7:00 AM', duration: '5 min'),
    ];
    const eveningSteps = [
      RoutineStep(title: 'Read', time: '9:00 PM', duration: '10 min'),
    ];

    await data_saver.saveRoutineSteps(
      morningSteps,
      period: RoutinePeriod.morning,
      directory: tempDirectory,
    );
    await data_saver.saveRoutineSteps(
      eveningSteps,
      period: RoutinePeriod.evening,
      directory: tempDirectory,
    );

    expect(
      (await data_saver.loadRoutineSteps(
        period: RoutinePeriod.morning,
        directory: tempDirectory,
      ))!.single.title,
      'Wake up',
    );
    expect(
      (await data_saver.loadRoutineSteps(
        period: RoutinePeriod.evening,
        directory: tempDirectory,
      ))!.single.title,
      'Read',
    );
  });

  test(
    'schedule time entries save separately and preserve routine steps',
    () async {
      const steps = [
        RoutineStep(title: 'Wake up', time: '7:00 AM', duration: '5 min'),
      ];
      await data_saver.saveRoutineSteps(
        steps,
        period: RoutinePeriod.morning,
        directory: tempDirectory,
      );

      await data_saver.saveScheduleTime(
        '06:45',
        period: RoutinePeriod.morning,
        directory: tempDirectory,
      );
      await data_saver.saveScheduleTime(
        '22:15',
        period: RoutinePeriod.evening,
        directory: tempDirectory,
      );

      expect(
        await data_saver.loadScheduleTime(
          period: RoutinePeriod.morning,
          directory: tempDirectory,
        ),
        '06:45',
      );
      expect(
        await data_saver.loadScheduleTime(
          period: RoutinePeriod.evening,
          directory: tempDirectory,
        ),
        '22:15',
      );
      expect(
        (await data_saver.loadRoutineSteps(
          period: RoutinePeriod.morning,
          directory: tempDirectory,
        ))!.single.title,
        'Wake up',
      );
    },
  );

  test('two saves at the same moment both end up in the file', () async {
    await Future.wait([
      data_saver.saveValue('a', 1, directory: tempDirectory),
      data_saver.saveValue('b', 2, directory: tempDirectory),
    ]);

    expect(await data_saver.loadValue('a', directory: tempDirectory), 1);
    expect(await data_saver.loadValue('b', directory: tempDirectory), 2);
  });

  test(
    'a broken file is kept as a backup and a fresh one is started',
    () async {
      await File(
        '${tempDirectory.path}${Platform.pathSeparator}LocalSaveFile.json',
      ).writeAsString('{not json');

      expect(await data_saver.loadValue('a', directory: tempDirectory), isNull);
      await data_saver.saveValue('a', 1, directory: tempDirectory);

      expect(await data_saver.loadValue('a', directory: tempDirectory), 1);
      expect(
        tempDirectory.listSync().where((f) => f.path.contains('.broken-')),
        hasLength(1),
      );
    },
  );

  test('every save tells listeners', () async {
    final before = data_saver.saveCount.value;
    await data_saver.saveValue('a', 1, directory: tempDirectory);
    expect(data_saver.saveCount.value, before + 1);
  });
}

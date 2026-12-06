import 'dart:convert';
import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/services/DataLayer/data_saver.dart'
    as data_saver;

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
        directory: Directory('${tempDirectory.path}${Platform.pathSeparator}'),
      );
      final loadedSteps = await data_saver.loadRoutineSteps(
        directory: Directory('${tempDirectory.path}${Platform.pathSeparator}'),
      );

      expect(loadedSteps.map((step) => step.toJson()).toList(), [
        for (final step in steps) step.toJson(),
      ]);
    },
  );

  test(
    'loadRoutineSteps returns an empty list when the file does not exist',
    () async {
      expect(
        await data_saver.loadRoutineSteps(directory: tempDirectory),
        isEmpty,
      );
    },
  );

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

      final steps = await data_saver.loadRoutineSteps(directory: tempDirectory);

      expect(steps.map((step) => step.toJson()).toList(), [
        {
          'title': 'Read',
          'time': '9:00 PM',
          'duration': '20 min',
          'isCompleted': false,
        },
      ]);
    },
  );
}

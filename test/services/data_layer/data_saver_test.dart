import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_rest_for_more/models/routines/activity.dart';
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
    'saveActivities writes activities that loadActivities can restore',
    () async {
      final activities = [
        Activity(
          time: '21:00',
          name: 'Read',
          duration: '20 min',
          icon: Icons.menu_book,
        ),
        Activity(
          time: '21:30',
          name: 'Prepare for bed',
          duration: '10 min',
          icon: Icons.bedtime,
        ),
      ];

      await data_saver.saveActivities(
        activities,
        directory: Directory(
          '${tempDirectory.path}${Platform.pathSeparator}',
        ),
      );
      final loadedActivities = await data_saver.loadActivities(
        directory: Directory(
          '${tempDirectory.path}${Platform.pathSeparator}',
        ),
      );

      expect(loadedActivities, hasLength(2));
      expect(
        loadedActivities.map((activity) => activity.convertToJson()).toList(),
        activities.map((activity) => activity.convertToJson()).toList(),
      );
    },
  );

  test(
    'loadActivities returns an empty list when the file does not exist',
    () async {
      expect(
        await data_saver.loadActivities(directory: tempDirectory),
        isEmpty,
      );
    },
  );
}

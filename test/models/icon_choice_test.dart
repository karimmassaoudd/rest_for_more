import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_application_rest_for_more/models/app_icons.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step_icon.dart';
import 'package:flutter_application_rest_for_more/services/data_layer/data_saver.dart'
    as data_saver;
import 'package:flutter_application_rest_for_more/services/focus/focus_profile_icons.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  group('Routine step icons', () {
    test('a picked icon is saved with the step', () {
      const step = RoutineStep(
        title: 'Read',
        time: '9:00 PM',
        duration: '10 min',
        icon: 'book',
      );
      final copy = RoutineStep.fromJson(step.toJson());

      expect(copy.icon, 'book');
      expect(iconForStep(copy), pickableIcons['book']);
    });

    test('steps without a pick guess from the title', () {
      const step = RoutineStep(
        title: 'Morning shower',
        time: '',
        duration: '5 min',
      );

      expect(step.toJson().containsKey('icon'), isFalse);
      expect(iconForStep(step), Icons.shower_outlined);
    });

    test('old saves with a number as icon still load', () {
      final step = RoutineStep.fromJson({
        'name': 'Read',
        'time': '21:00',
        'duration': '10 min',
        'icon': 456,
      });
      expect(step.icon, isNull);
    });

    test('ticking a step keeps its icon', () {
      const step = RoutineStep(
        title: 'Read',
        time: '',
        duration: '',
        icon: 'book',
      );
      expect(step.copyWith(isCompleted: true).icon, 'book');
    });
  });

  group('FocusProfileIcons', () {
    final icons = FocusProfileIcons.instance;
    late Directory saveDirectory;

    setUp(() async {
      saveDirectory = await Directory.systemTemp.createTemp(
        'profile_icons_test_',
      );
      data_saver.testSaveDirectory = saveDirectory;
      icons.resetForTest();
    });

    tearDown(() => saveDirectory.delete(recursive: true));

    test('profiles show their built-in icon until one is picked', () {
      expect(icons.iconFor('read'), Icons.menu_book_outlined);
      expect(icons.iconFor('my-own-profile'), Icons.notes);
    });

    test('a picked icon is saved and loads again', () async {
      await icons.setIcon('p2', 'coffee');
      expect(icons.iconFor('p2'), pickableIcons['coffee']);

      icons.resetForTest();
      await icons.load();
      expect(icons.keyFor('p2'), 'coffee');
    });

    test('built-in profiles keep their own icon', () async {
      await icons.setIcon('read', 'coffee');
      expect(icons.iconFor('read'), Icons.menu_book_outlined);
    });

    test('a deleted profile forgets its icon', () async {
      await icons.setIcon('p1', 'study');
      await icons.remove('p1');

      icons.resetForTest();
      await icons.load();
      expect(icons.keyFor('p1'), isNull);
    });
  });
}

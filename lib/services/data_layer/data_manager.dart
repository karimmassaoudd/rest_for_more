// The one place the app loads and saves data. It passes the work to
// data_saver.dart, which writes LocalSaveFile.json.
import 'dart:io';

import 'package:flutter/foundation.dart';

import '../../models/routines/routine_step.dart'
    show RoutinePeriod, RoutineStep;
import 'data_saver.dart' as data_saver;

Future<List<RoutineStep>?> loadRoutineSteps(
  RoutinePeriod period, {
  Directory? directory,
}) {
  return data_saver.loadRoutineSteps(period: period, directory: directory);
}

Future<void> saveRoutineSteps(
  List<RoutineStep> steps,
  RoutinePeriod period, {
  Directory? directory,
}) {
  return data_saver.saveRoutineSteps(
    steps,
    period: period,
    directory: directory,
  );
}

Future<String?> loadScheduleTime(RoutinePeriod period, {Directory? directory}) {
  return data_saver.loadScheduleTime(period: period, directory: directory);
}

Future<void> saveScheduleTime(
  String time,
  RoutinePeriod period, {
  Directory? directory,
}) {
  return data_saver.saveScheduleTime(
    time,
    period: period,
    directory: directory,
  );
}

/// The value saved under [key], or null. See data_saver.loadValue.
Future<Object?> loadValue(String key, {Directory? directory}) =>
    data_saver.loadValue(key, directory: directory);

/// Saves [value] under [key]; null removes it.
Future<void> saveValue(String key, Object? value, {Directory? directory}) =>
    data_saver.saveValue(key, value, directory: directory);

/// Changes what is saved under [key] without losing other saves.
Future<void> updateValue(
  String key,
  Object? Function(Object? current) update, {
  Directory? directory,
}) => data_saver.updateValue(key, update, directory: directory);

/// Changes after every save to the save file. Listen to it to reload
/// a screen when its data may have changed.
ValueListenable<int> get saveFileChanges => data_saver.saveCount;

/// The whole save file, for the backup.
Future<Map<String, dynamic>> loadAll({Directory? directory}) =>
    data_saver.loadAll(directory: directory);

/// Replaces the whole save file (restoring a backup).
Future<void> replaceAll(
  Map<String, dynamic> saveData, {
  Directory? directory,
}) => data_saver.replaceAll(saveData, directory: directory);

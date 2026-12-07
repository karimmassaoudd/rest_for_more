//here will the data be collected and fuctions called upon to save and load data, saved data function will be present in the data saver class and will be called upon by the data manager to save the data to a local file for now
import 'dart:io';

import '../../models/routines/routine_step.dart' show RoutinePeriod, RoutineStep;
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

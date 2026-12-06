//here will the data be collected and fuctions called upon to save and load data, saved data function will be present in the data saver class and will be called upon by the data manager to save the data to a local file for now
import '../../models/routines/routine_step.dart';
import 'data_saver.dart' as data_saver;

Future<List<RoutineStep>> loadedRoutineSteps() async {
  final steps = await data_saver.loadRoutineSteps();
  if (steps.isEmpty) {
    throw Exception('No routine steps found in the save file');
  }
  return steps;
}

Future<void> saveRoutineSteps(List<RoutineStep> steps) async {
  if (steps.isEmpty) {
    throw Exception('No routine steps to save');
  }
  await data_saver.saveRoutineSteps(steps);
}

void updateRoutineSleepTime(String sleepTime) {}

//here will the data be collected and fuctions called upon to save and load data, saved data function will be present in the data saver class and will be called upon by the data manager to save the data to a local file for now
import '../../models/routines/activity.dart';
import 'data_saver.dart' as data_saver;

Future<List<Activity>> loadedActivities() async {
  //this will load in the activities from the safe file and catch if the file is empty and return an empty list
  List<Activity> activities = await data_saver.loadActivities();
  if (activities.isEmpty) {
    throw Exception('No activities found in the save file');
  }
  return activities;
}

Future<void> saveActivities(List<Activity> activities) async {
  if (activities.isEmpty) {
    throw Exception('No activities to save');
  }
  await data_saver.saveActivities(activities);
}

void updateRoutineSleepTime(String sleepTime) {}

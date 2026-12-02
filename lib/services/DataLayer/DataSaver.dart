//here the save function will be present and will be used by the data manager to save the data to a local file for now
import '../../models/routines/activity.dart';
import 'dart:convert';
import 'dart:io';

String filePath = '../../data/localSaveFile.json';


void saveActivities(List<Activity> activities){
  //save list into json through the file path
  List<Map<String, dynamic>> activitiesJson = [];
  for (var act in activities) {
    activitiesJson.add(act.convertToJson());
  }
  File file = File(filePath);
  file.writeAsString(jsonEncode(activitiesJson));
}

List<Activity> loadActivities(){

  return <Activity>[];

}






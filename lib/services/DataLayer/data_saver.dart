//here the save function will be present and will be used by the data manager to save the data to a local file for now
import '../../models/routines/activity.dart';
import 'package:flutter/material.dart';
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
  //load list from json through the file path
  List<Activity> activities = [];
  File file = File(filePath);
  if (file.existsSync()) {
    String jsonString = file.readAsStringSync();
    List<dynamic> activitiesJson = jsonDecode(jsonString);
    for (var actJson in activitiesJson) {
      activities.add(Activity(
        time: actJson['time'],
        name: actJson['name'],
        duration: actJson['duration'],
        icon: IconData(actJson['icon'], fontFamily: 'MaterialIcons'),
      ));
    }
  }
  return activities;

}






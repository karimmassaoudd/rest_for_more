//here the save function will be present and will be used by the data manager to save the data to a local file for now
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/routines/activity.dart';

const String _fileName = 'LocalSaveFile.json';

Future<Directory> _getStorageDirectory({Directory? directory}) async {
  if (directory != null) return directory;

  if (Platform.isWindows) {
    var currentDirectory = Directory.current;
    while (true) {
      final projectDataDirectory = Directory(
        '${currentDirectory.path}${Platform.pathSeparator}Data',
      );
      final hasProjectManifest = File(
        '${currentDirectory.path}${Platform.pathSeparator}pubspec.yaml',
      ).existsSync();
      if (hasProjectManifest && projectDataDirectory.existsSync()) {
        return projectDataDirectory;
      }

      final parentDirectory = currentDirectory.parent;
      if (parentDirectory.path == currentDirectory.path) break;
      currentDirectory = parentDirectory;
    }
  }

  return getApplicationSupportDirectory();
}

Future<void> saveActivities(
  List<Activity> activities, {
  Directory? directory,
}) async {
  //save list into json through the file path
  final List<Map<String, dynamic>> activitiesJson = [];
  for (var act in activities) {
    activitiesJson.add(act.convertToJson());
  }

  final storageDirectory = await _getStorageDirectory(directory: directory);
  final file = File(
    '${storageDirectory.path}${Platform.pathSeparator}$_fileName',
  );
  await file.parent.create(recursive: true);
  await file.writeAsString(jsonEncode(activitiesJson));
}

Future<List<Activity>> loadActivities({Directory? directory}) async {
  //load list from json through the file path
  final List<Activity> activities = [];
  final storageDirectory = await _getStorageDirectory(directory: directory);
  final file = File(
    '${storageDirectory.path}${Platform.pathSeparator}$_fileName',
  );
  if (await file.exists()) {
    final jsonString = await file.readAsString();
    final List<dynamic> activitiesJson = jsonDecode(jsonString);
    for (var actJson in activitiesJson) {
      activities.add(
        Activity(
          time: actJson['time'],
          name: actJson['name'],
          duration: actJson['duration'],
          icon: IconData(actJson['icon'] as int, fontFamily: 'MaterialIcons'),
        ),
      );
    }
  }
  return activities;
}

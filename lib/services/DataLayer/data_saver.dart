//here the save function will be present and will be used by the data manager to save the data to a local file for now
import 'dart:convert';
import 'dart:io';

import 'package:path_provider/path_provider.dart';

import '../../models/routines/routine_step.dart' show RoutinePeriod, RoutineStep;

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

Future<void> saveRoutineSteps(
  List<RoutineStep> steps, {
  required RoutinePeriod period,
  Directory? directory,
}) async {
  final storageDirectory = await _getStorageDirectory(directory: directory);
  final file = File(
    '${storageDirectory.path}${Platform.pathSeparator}$_fileName',
  );
  await file.parent.create(recursive: true);

  final routines = await _readRoutines(file);
  routines[period.name] = steps.map((step) => step.toJson()).toList();
  await file.writeAsString(jsonEncode(routines));
}

Future<List<RoutineStep>?> loadRoutineSteps({
  required RoutinePeriod period,
  Directory? directory,
}) async {
  final storageDirectory = await _getStorageDirectory(directory: directory);
  final file = File(
    '${storageDirectory.path}${Platform.pathSeparator}$_fileName',
  );
  final routines = await _readRoutines(file);
  final stepsJson = routines[period.name] as List<dynamic>?;
  return stepsJson
      ?.map(
        (stepJson) => RoutineStep.fromJson(stepJson as Map<String, dynamic>),
      )
      .toList();
}

Future<Map<String, dynamic>> _readRoutines(File file) async {
  if (!await file.exists()) return {};

  final decoded = jsonDecode(await file.readAsString());
  if (decoded is List<dynamic>) {
    return {'evening': decoded};
  }
  if (decoded is Map<String, dynamic>) return decoded;

  throw const FormatException('Routine save file must contain an object.');
}

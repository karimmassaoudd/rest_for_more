// The app's one local save file (LocalSaveFile.json). Other code doesn't
// call this directly: it goes through data_manager.dart.
import 'dart:convert';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:path_provider/path_provider.dart';

import '../../models/routines/routine_step.dart'
    show RoutinePeriod, RoutineStep;

const String _fileName = 'LocalSaveFile.json';

/// Tests point this at a temp folder, so they never touch the real file.
@visibleForTesting
Directory? testSaveDirectory;

/// The last write that was started. Each write waits for the one before,
/// so two saves at the same moment can't undo each other's changes.
Future<void> _lastWrite = Future.value();

/// Goes up by one after every save, so screens (like Progress) can listen
/// and reload.
final ValueNotifier<int> saveCount = ValueNotifier(0);

String _scheduleTimeKey(RoutinePeriod period) => switch (period) {
  RoutinePeriod.morning => 'riseTime',
  RoutinePeriod.evening => 'sleepTime',
};

Future<Directory> _getStorageDirectory({Directory? directory}) async {
  if (directory != null) return directory;
  final testDirectory = testSaveDirectory;
  if (testDirectory != null) return testDirectory;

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

Future<File> _saveFile(Directory? directory) async {
  final storageDirectory = await _getStorageDirectory(directory: directory);
  return File('${storageDirectory.path}${Platform.pathSeparator}$_fileName');
}

// ------------------------------------------------------------------
// General access: each part of the app keeps its data under one key.
// Values must be JSON: maps, lists, strings, numbers, bools.
// ------------------------------------------------------------------

/// The value saved under [key], or null if there is none.
Future<Object?> loadValue(String key, {Directory? directory}) async {
  await _lastWrite; // see the result of saves that are still running
  final saveData = await _readSaveData(await _saveFile(directory));
  return saveData[key];
}

/// Saves [value] under [key]. Null removes the key.
Future<void> saveValue(String key, Object? value, {Directory? directory}) =>
    updateValue(key, (_) => value, directory: directory);

/// Gives [update] what is saved under [key] now and saves what it returns
/// (null removes the key). Use this to add to a list, so nothing saved
/// in between gets lost.
Future<void> updateValue(
  String key,
  Object? Function(Object? current) update, {
  Directory? directory,
}) {
  final write = _lastWrite.then((_) async {
    final file = await _saveFile(directory);
    final saveData = await _readSaveData(file, backUpIfBroken: true);
    final value = update(saveData[key]);
    if (value == null) {
      saveData.remove(key);
    } else {
      saveData[key] = value;
    }
    await _writeSaveData(file, saveData);
    saveCount.value++;
  });
  // The next write waits for this one, even if this one fails.
  _lastWrite = write.then((_) {}, onError: (Object _) {});
  return write;
}

// ------------------------------------------------------------------
// Routines (same behaviour as before, now built on the functions above)
// ------------------------------------------------------------------

Future<void> saveRoutineSteps(
  List<RoutineStep> steps, {
  required RoutinePeriod period,
  Directory? directory,
}) => saveValue(period.name, [
  for (final step in steps) step.toJson(),
], directory: directory);

Future<List<RoutineStep>?> loadRoutineSteps({
  required RoutinePeriod period,
  Directory? directory,
}) async {
  final stepsJson =
      await loadValue(period.name, directory: directory) as List<dynamic>?;
  return stepsJson
      ?.map(
        (stepJson) => RoutineStep.fromJson(stepJson as Map<String, dynamic>),
      )
      .toList();
}

Future<String?> loadScheduleTime({
  required RoutinePeriod period,
  Directory? directory,
}) async =>
    await loadValue(_scheduleTimeKey(period), directory: directory) as String?;

Future<void> saveScheduleTime(
  String time, {
  required RoutinePeriod period,
  Directory? directory,
}) => saveValue(_scheduleTimeKey(period), time, directory: directory);

// ------------------------------------------------------------------
// The whole file at once (backup and restore)
// ------------------------------------------------------------------

/// Everything in the save file.
Future<Map<String, dynamic>> loadAll({Directory? directory}) async {
  await _lastWrite;
  return _readSaveData(await _saveFile(directory));
}

/// Replaces the whole save file, e.g. with a restored backup.
Future<void> replaceAll(Map<String, dynamic> saveData, {Directory? directory}) {
  final write = _lastWrite.then((_) async {
    await _writeSaveData(await _saveFile(directory), saveData);
    saveCount.value++;
  });
  _lastWrite = write.then((_) {}, onError: (Object _) {});
  return write;
}

// ------------------------------------------------------------------
// Reading and writing the file
// ------------------------------------------------------------------

Future<Map<String, dynamic>> _readSaveData(
  File file, {
  bool backUpIfBroken = false,
}) async {
  if (!await file.exists()) return {};

  Object? decoded;
  try {
    decoded = jsonDecode(await file.readAsString());
  } on FormatException catch (error) {
    debugPrint('Save file is unreadable: $error');
    // Before writing a fresh file, keep the broken one to look at later.
    if (backUpIfBroken) {
      await file.rename(
        '${file.path}.broken-${DateTime.now().millisecondsSinceEpoch}',
      );
    }
    return {};
  }

  // The very first version saved only the evening steps, as a plain list.
  if (decoded is List<dynamic>) return {'evening': decoded};
  if (decoded is Map<String, dynamic>) return decoded;
  return {};
}

/// Writes to a temporary file first and then swaps it in, so a crash
/// halfway through a save can't leave a half-written save file.
Future<void> _writeSaveData(File file, Map<String, dynamic> saveData) async {
  await file.parent.create(recursive: true);
  final temporaryFile = File('${file.path}.tmp');
  await temporaryFile.writeAsString(jsonEncode(saveData), flush: true);
  await temporaryFile.rename(file.path);
}

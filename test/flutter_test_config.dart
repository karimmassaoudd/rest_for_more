import 'dart:async';
import 'dart:io';

import 'package:flutter_application_rest_for_more/services/data_layer/data_saver.dart'
    as data_saver;

/// Runs before every test file: the save file goes to a temp folder, so
/// tests never write into the real Data/LocalSaveFile.json. Tests that need
/// an empty save file per test set their own folder in setUp.
Future<void> testExecutable(FutureOr<void> Function() testMain) async {
  data_saver.testSaveDirectory = await Directory.systemTemp.createTemp(
    'rest_for_more_tests_',
  );
  await testMain();
}

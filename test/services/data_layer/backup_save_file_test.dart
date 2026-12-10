import 'dart:io';

import 'package:flutter_application_rest_for_more/services/data_layer/data_manager.dart'
    as data_manager;
import 'package:flutter_application_rest_for_more/services/data_layer/data_saver.dart'
    as data_saver;
import 'package:flutter_test/flutter_test.dart';

void main() {
  setUp(() async {
    data_saver.testSaveDirectory = await Directory.systemTemp.createTemp(
      'backup_save_file_',
    );
  });

  test('loadAll gives the whole save file, replaceAll swaps it', () async {
    await data_manager.saveValue('riseTime', '07:00');
    await data_manager.saveValue('sleepTime', '23:00');
    expect(await data_manager.loadAll(), {
      'riseTime': '07:00',
      'sleepTime': '23:00',
    });

    await data_manager.replaceAll({'riseTime': '06:30'});
    expect(await data_manager.loadValue('riseTime'), '06:30');
    expect(await data_manager.loadValue('sleepTime'), isNull);
  });

  test('replaceAll tells listening screens to reload', () async {
    final before = data_manager.saveFileChanges.value;
    await data_manager.replaceAll({});
    expect(data_manager.saveFileChanges.value, before + 1);
  });
}

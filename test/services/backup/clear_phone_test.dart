import 'package:flutter_application_rest_for_more/services/backup/backup_service.dart';
import 'package:flutter_application_rest_for_more/services/data_layer/data_manager.dart'
    as data_manager;
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../helpers/fake_app_blocker.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();
  final blocker = FakeAppBlocker();

  setUp(() async {
    blocker.install();
    blocker.profiles
      ..['focus'] = ['com.instagram.android']
      ..['my-own'] = [];
    SharedPreferences.setMockInitialValues({
      'alwaysAvailableApps': '{"focus":["com.spotify.music"]}',
      'routine_progress_morning': '["Stretch"]',
      'restoreOfferDismissed': '2026-12-01T10:00:00.000',
      'someSetting': 'kept',
    });
    await data_manager.replaceAll({
      'morning': [
        {'title': 'Stretch'},
      ],
      'routineHistory': {'2026-12-10': []},
    });
  });

  tearDown(blocker.uninstall);

  test('clears the save file, ticks, app lists and own profiles', () async {
    await BackupService.instance.clearThisPhone();

    expect(await data_manager.loadAll(), isEmpty);
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('alwaysAvailableApps'), '{}');
    expect(prefs.getString('routine_progress_morning'), isNull);
    expect(prefs.getString('restoreOfferDismissed'), isNull);
    expect(prefs.getString('someSetting'), 'kept');
    expect(blocker.methods, contains('deleteProfile'));
    expect(blocker.methods, contains('updateProfile'));
  });

  test('not while a focus session runs: nothing is cleared', () async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      'sessionEndTimeMillis',
      DateTime.now().add(const Duration(minutes: 20)).millisecondsSinceEpoch,
    );

    await expectLater(
      BackupService.instance.clearThisPhone(),
      throwsA(
        isA<BackupException>().having(
          (e) => e.problem,
          'problem',
          BackupProblem.sessionRunning,
        ),
      ),
    );
    expect(await data_manager.loadAll(), isNotEmpty);
    expect(blocker.methods, isNot(contains('deleteProfile')));
  });
}

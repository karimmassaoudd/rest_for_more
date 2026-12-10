import 'dart:convert';

import 'package:app_blocker/app_blocker.dart';
import 'package:flutter_application_rest_for_more/services/backup/backup_payload.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  const payload = BackupPayload(
    saveFile: {'morning': [], 'riseTime': '07:00'},
    profiles: [
      BlockProfile(
        id: 'focus',
        name: 'Focus',
        appIdentifiers: ['com.instagram.android'],
      ),
    ],
    alwaysAvailableApps: {
      'focus': ['com.spotify.music'],
    },
  );

  test('a backup survives the trip to JSON and back', () {
    final back = BackupPayload.fromJson(
      jsonDecode(jsonEncode(payload.toJson())),
    );
    expect(back.saveFile, payload.saveFile);
    expect(back.profiles.single.name, 'Focus');
    expect(back.profiles.single.appIdentifiers, ['com.instagram.android']);
    expect(back.alwaysAvailableApps, payload.alwaysAvailableApps);
  });

  test('a backup from a newer app version is refused', () {
    final json = payload.toJson()..['version'] = backupFormatVersion + 1;
    expect(() => BackupPayload.fromJson(json), throwsFormatException);
  });

  test('something that is not a backup is refused', () {
    expect(() => BackupPayload.fromJson('hello'), throwsFormatException);
    expect(() => BackupPayload.fromJson({'version': 1}), throwsFormatException);
  });

  test('broken profile entries are skipped', () {
    final json = payload.toJson()
      ..['profiles'] = [
        {'id': 'focus'},
        42,
        {
          'id': 'x',
          'name': 'X',
          'appIdentifiers': ['a', 3],
        },
      ];
    final back = BackupPayload.fromJson(json);
    expect(back.profiles.map((profile) => profile.id), ['x']);
    expect(back.profiles.single.appIdentifiers, ['a']);
  });
}

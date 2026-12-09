import 'package:flutter_application_rest_for_more/services/backup/backup_service.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('a new phone has no data: the backup may be offered', () {
    expect(BackupService.saveFileHasData({}), isFalse);
    expect(BackupService.saveFileHasData({'riseTime': '07:00'}), isFalse);
    expect(
      BackupService.saveFileHasData({'morning': [], 'focusSessions': []}),
      isFalse,
    );
  });

  test('routines or history count as data: no offer', () {
    expect(
      BackupService.saveFileHasData({
        'morning': [
          {'name': 'Stretch'},
        ],
      }),
      isTrue,
    );
    expect(
      BackupService.saveFileHasData({
        'routineHistory': {'2026-12-08': []},
      }),
      isTrue,
    );
  });
}

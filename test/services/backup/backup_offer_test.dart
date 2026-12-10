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

  test('the automatic backup runs once a week', () {
    final now = DateTime(2026, 12, 9, 12);
    expect(BackupService.autoBackupDue(null, now), isTrue);
    expect(
      BackupService.autoBackupDue(
        now.subtract(const Duration(days: 6, hours: 23)),
        now,
      ),
      isFalse,
    );
    expect(
      BackupService.autoBackupDue(now.subtract(const Duration(days: 7)), now),
      isTrue,
    );
  });
}

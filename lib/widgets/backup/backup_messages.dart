import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/backup/backup_payload.dart';
import '../../services/backup/backup_service.dart';

/// The message for a backup or load that didn't work.
String backupProblemText(AppLocalizations l10n, BackupProblem problem) =>
    switch (problem) {
      BackupProblem.unavailable => l10n.backupUnavailable,
      BackupProblem.notLoggedIn => l10n.backupNotLoggedIn,
      BackupProblem.sessionRunning => l10n.backupSessionRunning,
      BackupProblem.unreadable => l10n.backupUnreadable,
      BackupProblem.failed => l10n.backupFailed,
    };

/// E.g. "Tue, Dec 8, 23:32".
String formatBackupTime(BuildContext context, DateTime time) {
  final material = MaterialLocalizations.of(context);
  final clock = material.formatTimeOfDay(
    TimeOfDay.fromDateTime(time),
    alwaysUse24HourFormat: true,
  );
  return '${material.formatMediumDate(time)}, $clock';
}

/// Loads [backup] onto this phone and says how it went.
Future<void> applyBackup(BuildContext context, BackupPayload backup) async {
  final l10n = AppLocalizations.of(context);
  final messenger = ScaffoldMessenger.of(context);
  String message;
  try {
    await BackupService.instance.restore(backup);
    message = l10n.restoreDone;
  } on BackupException catch (error) {
    message = backupProblemText(l10n, error.problem);
  }
  messenger
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(content: Text(message)));
}

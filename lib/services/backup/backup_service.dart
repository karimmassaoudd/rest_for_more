import 'package:app_blocker/app_blocker.dart';
import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/focus/focus_profile_meta.dart';
import '../DataLayer/data_manager.dart' as data_manager;
import '../focus/always_available_apps_store.dart';
import '../focus/focus_profile_icons.dart';
import '../focus/profile_bootstrap.dart';
import '../focus/profile_events.dart';
import '../focus/session_store.dart';
import '../routines/routine_session_controller.dart';
import 'backup_payload.dart';
import 'supabase_connection.dart';

/// Why a backup or restore didn't happen. The Profile screen shows a
/// message for each.
enum BackupProblem {
  /// Keys missing, or Supabase didn't start (e.g. no internet at start).
  unavailable,
  notLoggedIn,

  /// Restore only: a focus session or routine is running.
  sessionRunning,

  /// The backup is damaged or was made by a newer app version.
  unreadable,

  /// Anything else, usually no internet.
  failed,
}

class BackupException implements Exception {
  const BackupException(this.problem, [this.cause]);

  final BackupProblem problem;
  final Object? cause;

  @override
  String toString() => 'BackupException($problem, $cause)';
}

/// Backs up this phone's data to Supabase and restores it (REST-112a/b).
///
/// One row per user in the `backups` table; a new backup replaces the old
/// one. Guests can't back up: their data stays on the phone. When something
/// fails, the data on the phone is left as it was.
class BackupService {
  BackupService._();
  static final instance = BackupService._();

  static const _table = 'backups';

  /// When the backup in the cloud was made. Null when there is none, or
  /// nobody is logged in.
  final lastBackup = ValueNotifier<DateTime?>(null);

  SupabaseClient get _client => SupabaseConnection.instance.client;

  Future<void> _checkCanUse() async {
    final connection = SupabaseConnection.instance;
    if (!connection.isReady) {
      throw const BackupException(BackupProblem.unavailable);
    }
    if (!await connection.hasLogin()) {
      throw const BackupException(BackupProblem.notLoggedIn);
    }
  }

  static DateTime? _time(Object? value) =>
      value is String ? DateTime.tryParse(value)?.toLocal() : null;

  /// Uploads everything on this phone, replacing the previous backup.
  Future<DateTime> backUpNow() async {
    await _checkCanUse();
    try {
      final payload = BackupPayload(
        saveFile: await data_manager.loadAll(),
        profiles: await AppBlocker.instance.getProfiles(),
        alwaysAvailableApps: await AlwaysAvailableAppsStore().getAll(),
      );
      final row = await _client
          .from(_table)
          .upsert({
            'data': payload.toJson(),
            'updated_at': DateTime.now().toUtc().toIso8601String(),
          })
          .select('updated_at')
          .single();
      final time = _time(row['updated_at']) ?? DateTime.now();
      lastBackup.value = time;
      return time;
    } catch (error) {
      debugPrint('Backup failed: $error');
      throw BackupException(BackupProblem.failed, error);
    }
  }

  /// Asks Supabase when the last backup was made (for "Last backup: …").
  /// Does nothing when offline or logged out.
  Future<void> refreshLastBackup() async {
    try {
      await _checkCanUse();
      final row = await _client.from(_table).select('updated_at').maybeSingle();
      lastBackup.value = row == null ? null : _time(row['updated_at']);
      if (kDebugMode) {
        debugPrint('Last backup: ${lastBackup.value ?? 'none yet'}');
      }
    } catch (error) {
      debugPrint('Could not check the last backup: $error');
    }
  }

  /// Called on log out.
  void clear() => lastBackup.value = null;

  /// Downloads the backup, or null when there is none yet.
  Future<BackupPayload?> download() async {
    await _checkCanUse();
    final Map<String, dynamic>? row;
    try {
      row = await _client.from(_table).select('data, updated_at').maybeSingle();
    } catch (error) {
      throw BackupException(BackupProblem.failed, error);
    }
    if (row == null) return null;
    lastBackup.value = _time(row['updated_at']);
    try {
      return BackupPayload.fromJson(row['data']);
    } on FormatException catch (error) {
      throw BackupException(BackupProblem.unreadable, error);
    }
  }

  /// Replaces the data on this phone with [backup]. Ask the user first:
  /// what is on the phone now is overwritten.
  Future<void> restore(BackupPayload backup) async {
    if (await SessionStore().isActive() ||
        RoutineSessionController.instance.period != null) {
      throw const BackupException(BackupProblem.sessionRunning);
    }
    try {
      await data_manager.replaceAll(backup.saveFile);
      await AlwaysAvailableAppsStore().replaceAll(backup.alwaysAvailableApps);
      await _restoreProfiles(backup.profiles);
      await FocusProfileIcons.instance.load();
      profilesChanged.value++;
    } catch (error) {
      debugPrint('Restore failed: $error');
      throw BackupException(BackupProblem.failed, error);
    }
  }

  /// Makes the profiles match the backup: updates existing ones, creates
  /// missing ones and deletes own profiles that aren't in it. Built-in
  /// profiles are never deleted.
  Future<void> _restoreProfiles(List<BlockProfile> profiles) async {
    final blocker = AppBlocker.instance;
    final existing = {
      for (final profile in await blocker.getProfiles()) profile.id: profile,
    };
    for (final profile in profiles) {
      final current = existing[profile.id];
      if (current == null) {
        await blocker.createProfile(profile);
      } else {
        await blocker.updateProfile(
          current.copyWith(
            name: profile.name,
            appIdentifiers: profile.appIdentifiers,
          ),
        );
      }
    }
    final keep = {for (final profile in profiles) profile.id};
    for (final id in existing.keys) {
      if (!keep.contains(id) && !metaFor(id).isCore) {
        await blocker.deleteProfile(id);
      }
    }
    await ensureCoreProfiles();
  }
}

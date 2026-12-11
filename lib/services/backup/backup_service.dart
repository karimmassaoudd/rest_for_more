import 'package:app_blocker/app_blocker.dart';
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../models/focus/focus_profile_meta.dart';
import '../data_layer/data_manager.dart' as data_manager;
import '../focus/always_available_apps_store.dart';
import '../focus/focus_profile_icons.dart';
import '../focus/profile_bootstrap.dart';
import '../focus/profile_events.dart';
import '../focus/session_store.dart';
import '../routines/routine_progress_storage.dart';
import '../routines/routine_session_controller.dart';
import 'backup_payload.dart';
import 'supabase_connection.dart';

/// Why a backup or restore didn't happen. The Profile screen shows a
/// message for each.
enum BackupProblem {
  /// Keys missing, or Supabase didn't start (e.g. no internet at start).
  unavailable,
  notLoggedIn,

  /// Restore or clear only: a focus session or routine is running.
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

/// Backs up this phone's data to Supabase and restores it (REST-112a/b),
/// and clears it from this phone.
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

  /// A backup to offer right after logging in on a phone without data.
  /// The tab shell asks the user; null means there's nothing to ask.
  final restoreOffer = ValueNotifier<({BackupPayload backup, DateTime time})?>(
    null,
  );

  /// The backup the user said "Not now" to, so it isn't offered again.
  static const _dismissedKey = 'restoreOfferDismissed';

  /// How often the automatic backup runs.
  static const autoBackupEvery = Duration(days: 7);

  /// True when an automatic backup is due: never backed up, or the last
  /// backup is [autoBackupEvery] old or older.
  static bool autoBackupDue(DateTime? last, DateTime now) =>
      last == null || now.difference(last) >= autoBackupEvery;

  bool _autoRunning = false;

  /// Save-file keys that hold the user's own data.
  static const _dataKeys = [
    'morning',
    'evening',
    'focusSessions',
    'routineHistory',
  ];

  /// True when the save file holds routines or history.
  static bool saveFileHasData(Map<String, dynamic> saveFile) =>
      _dataKeys.any((key) {
        final value = saveFile[key];
        return (value is List && value.isNotEmpty) ||
            (value is Map && value.isNotEmpty);
      });

  /// True when this phone already has the user's own data: routines,
  /// history, an own profile, or a profile with blocked apps.
  Future<bool> phoneHasData() async {
    if (saveFileHasData(await data_manager.loadAll())) return true;
    final profiles = await AppBlocker.instance.getProfiles();
    return profiles.any(
      (profile) =>
          profile.appIdentifiers.isNotEmpty || !metaFor(profile.id).isCore,
    );
  }

  /// Called when someone logs in (also at start when already logged in).
  Future<void> onLogin() async {
    if (!await refreshLastBackup()) return;
    await _checkRestoreOffer();
    await autoBackupIfDue();
  }

  /// The weekly backup: runs quietly when logged in, the phone has data,
  /// and the last backup is a week old or older. Called on login and when
  /// the app comes back to the front. Never shows an error.
  Future<void> autoBackupIfDue() async {
    if (_autoRunning || !autoBackupDue(lastBackup.value, DateTime.now())) {
      return;
    }
    _autoRunning = true;
    try {
      await _checkCanUse();
      // Never replace a backup with an empty phone (e.g. after a reinstall).
      if (!await phoneHasData()) return;
      // Don't overwrite a backup the user said "Not now" to.
      final last = lastBackup.value;
      final prefs = await SharedPreferences.getInstance();
      if (last != null &&
          prefs.getString(_dismissedKey) == last.toIso8601String()) {
        return;
      }
      await backUpNow();
      if (kDebugMode) debugPrint('Automatic backup done');
    } catch (error) {
      if (kDebugMode) debugPrint('Automatic backup skipped: $error');
    } finally {
      _autoRunning = false;
    }
  }

  /// Offers the backup when the phone has no data yet, a backup exists,
  /// and the user hasn't said "Not now" to that backup.
  Future<void> _checkRestoreOffer() async {
    try {
      if (await phoneHasData()) return;
      final backup = await download();
      final time = lastBackup.value;
      if (backup == null || time == null) return;
      final prefs = await SharedPreferences.getInstance();
      if (prefs.getString(_dismissedKey) == time.toIso8601String()) return;
      restoreOffer.value = (backup: backup, time: time);
    } catch (error) {
      debugPrint('Could not check for a backup to load: $error');
    }
  }

  /// "Not now": don't offer this backup again.
  Future<void> dismissRestoreOffer() async {
    final offer = restoreOffer.value;
    restoreOffer.value = null;
    if (offer == null) return;
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_dismissedKey, offer.time.toIso8601String());
  }

  /// Deletes the Clerk account and the backup together on the server
  /// (Supabase Edge Function "delete-account"). Throws [BackupException]
  /// when that didn't work; then nothing is deleted on this phone.
  Future<void> deleteAccountOnServer() async {
    await _checkCanUse();
    final token = await SupabaseConnection.instance.sessionToken();
    if (token == null) {
      throw const BackupException(BackupProblem.notLoggedIn);
    }
    try {
      final response = await _client.functions.invoke(
        'delete-account',
        headers: {'Authorization': 'Bearer $token'},
      );
      if (response.status != 200) {
        throw BackupException(BackupProblem.failed, response.data);
      }
      clear();
    } on BackupException {
      rethrow;
    } catch (error) {
      debugPrint('Deleting the account failed: $error');
      throw BackupException(BackupProblem.failed, error);
    }
  }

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
  /// Returns false when that couldn't be checked (offline, logged out).
  Future<bool> refreshLastBackup() async {
    try {
      await _checkCanUse();
      final row = await _client.from(_table).select('updated_at').maybeSingle();
      lastBackup.value = row == null ? null : _time(row['updated_at']);
      if (kDebugMode) {
        debugPrint('Last backup: ${lastBackup.value ?? 'none yet'}');
      }
      return true;
    } catch (error) {
      debugPrint('Could not check the last backup: $error');
      return false;
    }
  }

  /// Called on log out.
  void clear() {
    lastBackup.value = null;
    restoreOffer.value = null;
  }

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

  /// Deletes the user's data on this phone (REST-188): routines, history,
  /// focus sessions, icons, always-available apps, today's ticks and own
  /// profiles. Built-in profiles stay, with no blocked apps.
  /// The account, the online backup, theme and language are not touched.
  Future<void> clearThisPhone() async {
    if (await SessionStore().isActive() ||
        RoutineSessionController.instance.period != null) {
      throw const BackupException(BackupProblem.sessionRunning);
    }
    try {
      await data_manager.replaceAll({});
      await AlwaysAvailableAppsStore().replaceAll({});
      await const RoutineProgressStorage().clearTicks();
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove(_dismissedKey);
      // Deletes own profiles and makes sure the built-in ones exist.
      await _restoreProfiles(const []);
      final blocker = AppBlocker.instance;
      for (final profile in await blocker.getProfiles()) {
        if (profile.appIdentifiers.isNotEmpty) {
          await blocker.updateProfile(profile.copyWith(appIdentifiers: []));
        }
      }
      await FocusProfileIcons.instance.load();
      profilesChanged.value++;
    } catch (error) {
      debugPrint('Clearing this phone failed: $error');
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

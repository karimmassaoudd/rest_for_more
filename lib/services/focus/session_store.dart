import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/focus/focus_session_record.dart';
import 'focus_session_history.dart';

/// Saves the running focus session on the phone, so it survives the app
/// being closed: start and end time, profile, breaks and pauses.
/// Also keeps the timer settings (last duration, custom presets).
///
/// When the session ends, [clear] first saves it in the session history,
/// then forgets it.
///
/// All times are milliseconds since epoch. Don't rename the keys:
/// that would lose a session that is running during an update.
class SessionStore {
  static const _endTimeKey = 'sessionEndTimeMillis';
  static const _profileNameKey = 'sessionProfileName';
  static const _breakEndKey = 'sessionBreakEndMillis';
  static const _pausesUsedKey = 'sessionPausesUsed';
  static const _pausesAllowedKey = 'sessionPausesAllowed';
  static const _profileIdKey = 'sessionProfileId';
  static const _startKey = 'sessionStartMillis';
  static const _plannedKey = 'sessionPlannedMillis';
  static const _breakMillisKey = 'sessionBreakMillis';
  static const _utcOffsetKey = 'sessionUtcOffsetMinutes';
  static const _blockedAppsKey = 'sessionBlockedApps';
  static const _blockedAttemptsKey = 'sessionBlockedAttempts';
  static const _alwaysAvailableAppsKey = 'sessionAlwaysAvailableApps';
  static const _emergencyUnlockKey = 'sessionEmergencyUnlockMillis';
  static const _emergencyCancelsKey = 'sessionEmergencyCancels';
  static const _totalMillisKey = 'totalTimeInMillis';
  static const _customPresetsKey = 'customPresets';

  /// Prefs re-read from disk, in case another part of the app
  /// (or a notification) changed them in the meantime.
  Future<SharedPreferences> _fresh() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs;
  }

  // ---------- running session ----------

  Future<String?> profileName() async =>
      (await _fresh()).getString(_profileNameKey);

  Future<String?> profileId() async =>
      (await _fresh()).getString(_profileIdKey);

  Future<void> setProfileId(String id) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileIdKey, id);
  }

  Future<void> setProfileName(String name) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_profileNameKey, name);
  }

  /// Starts the session clock: it ends [remainingMillis] after [from]
  /// (default: now).
  Future<void> setEndIn(int remainingMillis, {DateTime? from}) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(
      _endTimeKey,
      (from ?? DateTime.now()).millisecondsSinceEpoch + remainingMillis,
    );
  }

  /// Remembers when and how long the session was planned, for its
  /// history entry. Called when the session starts.
  Future<void> setStartInfo({
    required DateTime startedAt,
    required int plannedMillis,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_startKey, startedAt.millisecondsSinceEpoch);
    await prefs.setInt(_plannedKey, plannedMillis);
    await prefs.setInt(_utcOffsetKey, startedAt.timeZoneOffset.inMinutes);
    await prefs.setInt(_breakMillisKey, 0);
    await prefs.remove(_emergencyUnlockKey);
    await prefs.remove(_emergencyCancelsKey);
    await prefs.remove(_blockedAttemptsKey);
  }

  /// The apps that were actually blocked when the session started.
  Future<void> setBlockedApps(List<String> apps) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_blockedAppsKey, apps);
  }

  /// The apps the user kept available when the session started.
  Future<void> setAlwaysAvailableApps(List<String> apps) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList(_alwaysAvailableAppsKey, apps);
  }

  /// Saves the session in the history, then forgets it (the timer settings
  /// stay). Safe to call twice: the second time there's nothing to save.
  Future<void> clear() async {
    await _saveToHistory();
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_endTimeKey);
    await prefs.remove(_profileNameKey);
    await prefs.remove(_breakEndKey);
    await prefs.remove(_pausesUsedKey);
    await prefs.remove(_pausesAllowedKey);
    await prefs.remove(_profileIdKey);
    await prefs.remove(_startKey);
    await prefs.remove(_plannedKey);
    await prefs.remove(_breakMillisKey);
    await prefs.remove(_utcOffsetKey);
    await prefs.remove(_blockedAppsKey);
    await prefs.remove(_alwaysAvailableAppsKey);
    await prefs.remove(_emergencyUnlockKey);
    await prefs.remove(_emergencyCancelsKey);
    await prefs.remove(_blockedAttemptsKey);
  }

  /// Writes the history entry for the session that is ending.
  /// Does nothing if no session was started. Never throws: a failed
  /// history entry must not stop the session from ending.
  Future<void> _saveToHistory() async {
    try {
      final prefs = await _fresh();
      final start = prefs.getInt(_startKey);
      // Emergency unlock: the block screen removed the end time and saved
      // when the user unlocked instead.
      final unlockedAt = prefs.getInt(_emergencyUnlockKey);
      final end = unlockedAt ?? prefs.getInt(_endTimeKey);
      if (start == null || end == null) return;

      // Ended while the app was closed: it ended at the planned end,
      // not now when the app noticed.
      final now = DateTime.now().millisecondsSinceEpoch;
      final endedAt = now < end ? now : end;

      // Stopped during a break: only the part of the break that passed.
      var breakMillis = prefs.getInt(_breakMillisKey) ?? 0;
      final breakEnd = prefs.getInt(_breakEndKey) ?? 0;
      if (breakEnd > endedAt) breakMillis -= breakEnd - endedAt;
      if (breakMillis < 0) breakMillis = 0;

      await const FocusSessionHistory().add(
        FocusSessionRecord(
          startedAt: DateTime.fromMillisecondsSinceEpoch(start),
          endedAt: DateTime.fromMillisecondsSinceEpoch(endedAt),
          utcOffsetMinutes: prefs.getInt(_utcOffsetKey) ?? 0,
          profileId: prefs.getString(_profileIdKey) ?? '',
          profileName: prefs.getString(_profileNameKey) ?? '',
          plannedMillis: prefs.getInt(_plannedKey) ?? 0,
          breakMillis: breakMillis,
          breaksTaken: prefs.getInt(_pausesUsedKey) ?? 0,
          breaksAllowed: prefs.getInt(_pausesAllowedKey) ?? 0,
          blockedApps: prefs.getStringList(_blockedAppsKey) ?? const [],
          alwaysAvailableApps:
              prefs.getStringList(_alwaysAvailableAppsKey) ?? const [],
          endReason: unlockedAt != null
              ? SessionEndReason.emergencyUnlock
              : now >= end
              ? SessionEndReason.timeUp
              : SessionEndReason.stopped,
          emergencyUnlocks: unlockedAt != null ? 1 : 0,
          emergencyUnlockCancels: prefs.getInt(_emergencyCancelsKey) ?? 0,
          blockedAttempts: _blockedAttempts(prefs),
        ),
      );
    } catch (error) {
      debugPrint('Saving the session to history failed: $error');
    }
  }

  /// Attempts per app, counted by the block screen. Unreadable = none.
  Map<String, int> _blockedAttempts(SharedPreferences prefs) {
    final raw = prefs.getString(_blockedAttemptsKey);
    if (raw == null) return const {};
    try {
      return (jsonDecode(raw) as Map<String, dynamic>).map(
        (app, count) => MapEntry(app, count as int),
      );
    } catch (_) {
      return const {};
    }
  }

  /// Focus time left, or null when no session was started.
  /// During a break it stays frozen at the break's end.
  Future<int?> remainingMillis() async {
    final prefs = await _fresh();
    final end = prefs.getInt(_endTimeKey);
    if (end == null) return null;
    final now = DateTime.now().millisecondsSinceEpoch;
    final breakEnd = prefs.getInt(_breakEndKey) ?? 0;
    return end - (breakEnd > now ? breakEnd : now);
  }

  /// True when a session was started and is over: its time is up, or it
  /// was ended with an emergency unlock on the block screen.
  Future<bool> hasExpired() async {
    if ((await _fresh()).getInt(_emergencyUnlockKey) != null) return true;
    final left = await remainingMillis();
    return left != null && left <= 0;
  }

  /// True while a session is running.
  Future<bool> isActive() async {
    final left = await remainingMillis();
    return left != null && left > 0;
  }

  Future<int?> endAt() async => (await _fresh()).getInt(_endTimeKey);

  /// 0 when there is no break.
  Future<int> breakEnd() async => (await _fresh()).getInt(_breakEndKey) ?? 0;

  Future<int> pausesUsed() async =>
      (await _fresh()).getInt(_pausesUsedKey) ?? 0;

  Future<int> pausesAllowed() async =>
      (await _fresh()).getInt(_pausesAllowedKey) ?? 0;

  /// Called when a session starts: sets the allowance and resets the rest.
  Future<void> setPausesAllowed(int allowed) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_pausesAllowedKey, allowed);
    await prefs.setInt(_pausesUsedKey, 0);
    await prefs.remove(_breakEndKey);
  }

  /// Starts a break: the session end moves back by the break length,
  /// and the break time is added up for the history entry.
  Future<void> startBreak(Duration length) async {
    final prefs = await _fresh();
    final end = prefs.getInt(_endTimeKey);
    if (end == null) return;
    final now = DateTime.now().millisecondsSinceEpoch;
    await prefs.setInt(_breakEndKey, now + length.inMilliseconds);
    await prefs.setInt(_endTimeKey, end + length.inMilliseconds);
    await prefs.setInt(_pausesUsedKey, (prefs.getInt(_pausesUsedKey) ?? 0) + 1);
    await prefs.setInt(
      _breakMillisKey,
      (prefs.getInt(_breakMillisKey) ?? 0) + length.inMilliseconds,
    );
  }

  // ---------- timer settings (not part of a running session) ----------

  Future<int?> totalMillis() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getInt(_totalMillisKey);
  }

  /// Custom presets in minutes (stored as strings).
  Future<List<int>> customPresets() async {
    final prefs = await SharedPreferences.getInstance();
    return (prefs.getStringList(_customPresetsKey) ?? [])
        .map((e) => int.tryParse(e))
        .whereType<int>()
        .toList();
  }

  Future<void> saveTimerSettings({
    required int totalMillis,
    required List<int> customPresets,
  }) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setInt(_totalMillisKey, totalMillis);
    await prefs.setStringList(
      _customPresetsKey,
      customPresets.map((e) => e.toString()).toList(),
    );
  }
}

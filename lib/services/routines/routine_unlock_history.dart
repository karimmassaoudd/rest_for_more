import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../data_layer/data_manager.dart' as data_manager;
import 'routine_progress_storage.dart';

/// One emergency unlock that ended a routine early.
class RoutineUnlock {
  const RoutineUnlock({required this.date, required this.period});

  /// The routine day, e.g. "2026-12-11" (starts at 04:00, like the history).
  final String date;

  /// "morning" or "evening".
  final String period;

  Map<String, Object> toJson() => {'date': date, 'period': period};
}

/// Emergency unlocks that ended a routine (REST-156), kept in the save file
/// under [saveKey], so they're in the backup and cleared with the rest.
///
/// The block screen can't write the save file: it leaves a note in
/// SharedPreferences ([noteKey], see SessionTimes.clearRoutine in the
/// app_blocker plugin), and [recordPendingUnlock] moves it into the history.
class RoutineUnlockHistory {
  const RoutineUnlockHistory();

  /// Don't rename: saved unlocks use it.
  static const saveKey = 'routineUnlocks';

  /// Written by the block screen: {"period": "morning", "at": millis}.
  @visibleForTesting
  static const noteKey = 'routineEmergencyUnlock';

  /// Saves the note the block screen left, if there is one. Called when the
  /// app starts and whenever it comes back to the front.
  Future<void> recordPendingUnlock() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      await prefs.reload();
      final raw = prefs.getString(noteKey);
      if (raw == null) return;
      try {
        final note = jsonDecode(raw) as Map<String, dynamic>;
        await add(
          period: note['period'] as String,
          at: DateTime.fromMillisecondsSinceEpoch(note['at'] as int),
        );
      } finally {
        // Also an unreadable note goes, so it isn't tried again forever.
        await prefs.remove(noteKey);
      }
    } catch (error) {
      debugPrint('Recording the routine unlock failed: $error');
    }
  }

  /// Adds one unlock of [period] at [at].
  Future<void> add({required String period, required DateTime at}) {
    final unlock = RoutineUnlock(
      date: const RoutineProgressStorage().progressDay(at),
      period: period,
    );
    return data_manager.updateValue(
      saveKey,
      (saved) => [if (saved is List) ...saved, unlock.toJson()],
    );
  }

  /// Every saved unlock, oldest first. Unreadable entries are skipped.
  Future<List<RoutineUnlock>> loadAll() async {
    final saved = await data_manager.loadValue(saveKey);
    return [
      if (saved is List)
        for (final entry in saved)
          if (entry is Map &&
              entry['date'] is String &&
              entry['period'] is String)
            RoutineUnlock(
              date: entry['date'] as String,
              period: entry['period'] as String,
            ),
    ];
  }
}

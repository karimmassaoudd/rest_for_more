import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/focus/focus_session_record.dart';
import '../data_layer/data_manager.dart' as data_manager;

/// The focus session history: one entry per finished session, kept in the
/// app's save file (LocalSaveFile.json) under [saveKey].
///
/// Older versions kept it in SharedPreferences; the first load or save
/// moves it into the save file.
///
/// An entry that can't be read is skipped, so one broken entry can't make
/// the whole history unreadable.
/// Don't rename [saveKey]: that would lose the saved history.
class FocusSessionHistory {
  const FocusSessionHistory();

  /// Key of the history in the save file.
  static const saveKey = 'focusSessions';

  /// Where older versions kept the history.
  static const _oldPrefsKey = 'focus_session_history_v1';

  /// All saved sessions, oldest first. Unreadable entries are skipped.
  Future<List<FocusSessionRecord>> loadAll() async {
    await _moveOldHistory();
    final saved = await data_manager.loadValue(saveKey);
    final records = <FocusSessionRecord>[];
    if (saved is List) {
      for (final entry in saved) {
        final record = _decode(entry);
        if (record != null) records.add(record);
      }
    }
    records.sort((a, b) => a.startedAt.compareTo(b.startedAt));
    return records;
  }

  /// Sessions that started from [from] (inclusive) until [to] (exclusive),
  /// e.g. one day or one month for the Progress page.
  Future<List<FocusSessionRecord>> loadBetween(
    DateTime from,
    DateTime to,
  ) async {
    final all = await loadAll();
    return all
        .where((r) => !r.startedAt.isBefore(from) && r.startedAt.isBefore(to))
        .toList();
  }

  /// Saves [record]. An entry with the same id (start time) is replaced,
  /// so saving the same session twice never creates a duplicate.
  Future<void> add(FocusSessionRecord record) async {
    await _moveOldHistory();
    await data_manager.updateValue(
      saveKey,
      (saved) => _withEntries(saved, [record.toJson()]),
    );
  }

  /// Moves a history saved by an older version into the save file, once.
  Future<void> _moveOldHistory() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload(); // another part of the app may have changed them
    final oldEntries = prefs.getStringList(_oldPrefsKey);
    if (oldEntries == null) return;

    final oldRecords = <Map<String, dynamic>>[];
    for (final entry in oldEntries) {
      try {
        oldRecords.add(jsonDecode(entry) as Map<String, dynamic>);
      } catch (error) {
        debugPrint('Skipping unreadable focus session entry: $error');
      }
    }
    await data_manager.updateValue(
      saveKey,
      (saved) => _withEntries(saved, oldRecords),
    );
    await prefs.remove(_oldPrefsKey);
  }

  /// The [saved] list plus [newEntries]. A saved entry with the same id as
  /// a new one is left out, so it gets replaced instead of doubled.
  static List<Object?> _withEntries(
    Object? saved,
    List<Map<String, dynamic>> newEntries,
  ) {
    final newIds = newEntries
        .map((entry) => _decode(entry)?.id)
        .whereType<String>()
        .toSet();
    return [
      if (saved is List)
        for (final entry in saved)
          if (!newIds.contains(_decode(entry)?.id)) entry,
      ...newEntries,
    ];
  }

  static FocusSessionRecord? _decode(Object? entry) {
    try {
      return FocusSessionRecord.fromJson(entry as Map<String, dynamic>);
    } catch (error) {
      debugPrint('Skipping unreadable focus session entry: $error');
      return null;
    }
  }
}

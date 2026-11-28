import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/focus/focus_session_record.dart';

/// The focus session history on the phone: one entry per finished
/// session. Same idea as RoutineProgressStorage.
///
/// Each entry is saved as its own JSON string, so one broken entry can't
/// make the whole history unreadable.
/// Don't rename the key: that would lose the saved history.
class FocusSessionHistory {
  const FocusSessionHistory();

  static const _historyKey = 'focus_session_history_v1';

  /// Prefs re-read from disk, in case another part of the app changed them.
  Future<SharedPreferences> _fresh() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.reload();
    return prefs;
  }

  /// All saved sessions, oldest first. Unreadable entries are skipped.
  Future<List<FocusSessionRecord>> loadAll() async {
    final prefs = await _fresh();
    final records = <FocusSessionRecord>[];
    for (final entry in prefs.getStringList(_historyKey) ?? const <String>[]) {
      final record = _decode(entry);
      if (record != null) records.add(record);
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
    final prefs = await _fresh();
    final entries =
        (prefs.getStringList(_historyKey) ?? <String>[])
            .where((entry) => _decode(entry)?.id != record.id)
            .toList()
          ..add(jsonEncode(record.toJson()));
    await prefs.setStringList(_historyKey, entries);
  }

  FocusSessionRecord? _decode(String entry) {
    try {
      return FocusSessionRecord.fromJson(
        jsonDecode(entry) as Map<String, dynamic>,
      );
    } catch (error) {
      debugPrint('Skipping unreadable focus session entry: $error');
      return null;
    }
  }
}

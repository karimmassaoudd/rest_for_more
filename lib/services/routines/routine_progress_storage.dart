import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../models/routines/routine_step.dart';
import '../data_layer/data_manager.dart' as data_manager;

/// Remembers which routine steps the user ticked off today, separately for
/// the morning and the evening routine, and keeps one history record per day.
///
/// A "routine day" starts at 04:00 ([progressDay]), so an evening routine
/// that runs past midnight still counts for the evening it started. The
/// ticks are saved together with their day; RoutineScreen clears them when
/// a new day has started.
///
/// Today's ticks stay in SharedPreferences (screen state, reset every day).
/// The history is kept in the app's save file (LocalSaveFile.json) under
/// [historySaveKey]; older versions kept it in SharedPreferences, and the
/// first load or save moves it over.
///
/// Steps are saved by their title, so renaming a step "unticks" it.
class RoutineProgressStorage {
  const RoutineProgressStorage();

  static const _morningKey = 'routine_progress_morning';
  static const _eveningKey = 'routine_progress_evening';
  static const _dayKey = 'routine_progress_day';

  /// Key of the history in the save file. Don't rename it: that would lose
  /// the saved history.
  static const historySaveKey = 'routineHistory';

  /// Where older versions kept the history.
  static const _oldHistoryKey = 'routine_history_v1';

  /// Hour at which a new routine day starts.
  static const dayStartHour = 4;

  String _keyFor(RoutinePeriod period) => switch (period) {
    RoutinePeriod.morning => _morningKey,
    RoutinePeriod.evening => _eveningKey,
  };

  /// "2026-11-17" for [time]; before 04:00 it's still the previous day.
  String progressDay(DateTime time) =>
      _dateKey(time.subtract(const Duration(hours: dayStartHour)));

  // ------------------------------------------------------------------
  // Today's ticks (SharedPreferences)
  // ------------------------------------------------------------------

  /// The routine day the saved ticks belong to, or null if none were saved.
  Future<String?> savedDay() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_dayKey);
  }

  /// Titles of the completed steps, or null if nothing was saved yet.
  Future<Set<String>?> loadCompletedTasks(RoutinePeriod period) async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getStringList(_keyFor(period))?.toSet();
  }

  /// Saves the titles of the completed [steps] (replaces what was saved),
  /// for today's routine day.
  Future<void> saveCompletedTasks(
    RoutinePeriod period,
    Iterable<RoutineStep> steps, {
    DateTime? now,
  }) async {
    final preferences = await SharedPreferences.getInstance();
    final completedTitles = steps
        .where((step) => step.isCompleted)
        .map((step) => step.title)
        .toList();
    await preferences.setStringList(_keyFor(period), completedTitles);
    await preferences.setString(_dayKey, progressDay(now ?? DateTime.now()));
  }

  /// A new day started: forget both routines' ticks. The previous day is
  /// already in the history, because [saveToday] runs on every change.
  Future<void> clearTicks({DateTime? now}) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.remove(_morningKey);
    await preferences.remove(_eveningKey);
    await preferences.setString(_dayKey, progressDay(now ?? DateTime.now()));
  }

  // ------------------------------------------------------------------
  // History (save file)
  // ------------------------------------------------------------------

  /// Every saved day, oldest first. Unreadable days are skipped.
  Future<List<RoutineDayRecord>> loadHistory() async {
    await _moveOldHistory();
    final saved = await data_manager.loadValue(historySaveKey);
    final records = <RoutineDayRecord>[];
    if (saved is List) {
      for (final entry in saved) {
        final record = _decode(entry);
        if (record != null) records.add(record);
      }
    }
    records.sort((a, b) => a.date.compareTo(b.date));
    return records;
  }

  /// Writes today's record: the counts, plus every step and whether it was
  /// done (so the Progress tab can later show which steps, and when a
  /// routine changed).
  Future<void> saveToday({
    required Iterable<RoutineStep> morningSteps,
    required Iterable<RoutineStep> eveningSteps,
    DateTime? now,
  }) => saveDay(
    RoutineDayRecord(
      date: progressDay(now ?? DateTime.now()),
      morningCompleted: morningSteps.where((step) => step.isCompleted).length,
      morningTotal: morningSteps.length,
      eveningCompleted: eveningSteps.where((step) => step.isCompleted).length,
      eveningTotal: eveningSteps.length,
      morningSteps: _results(morningSteps),
      eveningSteps: _results(eveningSteps),
    ),
  );

  /// Saves [record]; a saved day with the same date is replaced.
  Future<void> saveDay(RoutineDayRecord record) async {
    await _moveOldHistory();
    await data_manager.updateValue(
      historySaveKey,
      (saved) => _withDays(_savedDays(saved), [record.toJson()]),
    );
  }

  /// Moves a history saved by an older version into the save file, once.
  /// Days already in the save file win over the old copy.
  Future<void> _moveOldHistory() async {
    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_oldHistoryKey);
    if (raw == null) return;

    var oldDays = <Map<String, dynamic>>[];
    try {
      oldDays = _savedDays(jsonDecode(raw));
    } on FormatException catch (error) {
      debugPrint('Old routine history is unreadable: $error');
    }
    await data_manager.updateValue(
      historySaveKey,
      (saved) => _withDays(oldDays, _savedDays(saved)),
    );
    await preferences.remove(_oldHistoryKey);
  }

  /// The days in a saved list; anything that isn't a day is dropped.
  static List<Map<String, dynamic>> _savedDays(Object? saved) => [
    if (saved is List)
      for (final day in saved)
        if (day is Map<String, dynamic>) day,
  ];

  /// [days] plus [newDays]; a day in [days] with the same date as one in
  /// [newDays] is replaced.
  static List<Map<String, dynamic>> _withDays(
    List<Map<String, dynamic>> days,
    List<Map<String, dynamic>> newDays,
  ) {
    final newDates = {for (final day in newDays) day['date']};
    return [
      for (final day in days)
        if (!newDates.contains(day['date'])) day,
      ...newDays,
    ];
  }

  static RoutineDayRecord? _decode(Object? entry) {
    try {
      return RoutineDayRecord.fromJson(entry as Map<String, dynamic>);
    } catch (error) {
      debugPrint('Skipping unreadable routine day: $error');
      return null;
    }
  }

  static List<RoutineStepResult> _results(Iterable<RoutineStep> steps) => [
    for (final step in steps)
      RoutineStepResult(title: step.title, done: step.isCompleted),
  ];

  String _dateKey(DateTime value) =>
      '${value.year.toString().padLeft(4, '0')}-${value.month.toString().padLeft(2, '0')}-${value.day.toString().padLeft(2, '0')}';
}

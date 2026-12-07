import 'dart:convert';
import 'dart:io';

import 'package:shared_preferences/shared_preferences.dart';

import '../../models/routines/routine_step.dart';
import '../../models/routines/default_evening_activities.dart'
    show defaultRoutineSleepTime;
import '../../models/routines/default_routine_steps.dart';
import '../../models/routines/routine_time.dart';
import '../DataLayer/data_manager.dart' as data_manager;

export '../../models/routines/default_evening_activities.dart'
    show defaultRoutineSleepTime;

/// Persists one routine's steps and its rise or sleep time.
class RoutineStepsStorage {
  const RoutineStepsStorage({required this.period, this.directory});

  static const _morningStepsKey = 'routine_morning_steps_v1';
  static const _eveningStepsKey = 'routine_evening_activities_v1';
  static const _morningTimeKey = 'routine_rise_time_v1';
  static const _eveningTimeKey = 'routine_sleep_time';

  final RoutinePeriod period;
  final Directory? directory;

  String get _stepsKey => switch (period) {
    RoutinePeriod.morning => _morningStepsKey,
    RoutinePeriod.evening => _eveningStepsKey,
  };

  String get _timeKey => switch (period) {
    RoutinePeriod.morning => _morningTimeKey,
    RoutinePeriod.evening => _eveningTimeKey,
  };

  String get _defaultTime => switch (period) {
    RoutinePeriod.morning => defaultRoutineRiseTime,
    RoutinePeriod.evening => defaultRoutineSleepTime,
  };

  List<RoutineStep> getRoutineSteps() => List.of(switch (period) {
    RoutinePeriod.morning => defaultMorningSteps,
    RoutinePeriod.evening => defaultEveningSteps,
  });

  /// The saved rise / sleep time ("HH:mm"), or its default.
  Future<String> loadScheduleTime() async {
    final preferences = await SharedPreferences.getInstance();
    return preferences.getString(_timeKey) ?? _defaultTime;
  }

  Future<void> saveScheduleTime(String time) async {
    final preferences = await SharedPreferences.getInstance();
    await preferences.setString(_timeKey, time);
  }

  /// Loads saved steps, or the starter routine when no steps were saved.
  Future<List<RoutineStep>> loadRoutineSteps() async {
    final savedSteps = await data_manager.loadRoutineSteps(
      period,
      directory: directory,
    );
    if (savedSteps != null) return savedSteps;

    final preferences = await SharedPreferences.getInstance();
    final raw = preferences.getString(_stepsKey);
    if (raw == null) return getRoutineSteps();
    try {
      final steps = (jsonDecode(raw) as List<dynamic>)
          .map((item) => RoutineStep.fromJson(item as Map<String, dynamic>))
          .toList();
      await data_manager.saveRoutineSteps(steps, period, directory: directory);
      await preferences.remove(_stepsKey);
      return steps;
    } on FormatException {
      return getRoutineSteps();
    }
  }

  Future<void> saveRoutineSteps(Iterable<RoutineStep> steps) {
    return data_manager.saveRoutineSteps(
      steps.toList(),
      period,
      directory: directory,
    );
  }
}

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_time.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';

void main() {
  test('routine times parse both 12-hour and legacy 24-hour values', () {
    final morning = parseRoutineTime('7:05 AM');
    final evening = parseRoutineTime('9:30 PM');
    final legacy = parseRoutineTime('21:30');

    expect([morning.hour, morning.minute], [7, 5]);
    expect([evening.hour, evening.minute], [21, 30]);
    expect([legacy.hour, legacy.minute], [21, 30]);
  });

  test('routine times format midnight and noon correctly', () {
    expect(formatRoutineTime(const TimeOfDay(hour: 0, minute: 5)), '12:05 AM');
    expect(formatRoutineTime(const TimeOfDay(hour: 12, minute: 0)), '12:00 PM');
  });

  test('steps sort by start time; equal times keep their order', () {
    const steps = [
      RoutineStep(title: 'Read', time: '9:30 PM', duration: '20 min'),
      RoutineStep(title: 'Tea', time: '9:00 PM', duration: '5 min'),
      RoutineStep(title: 'Dishes', time: '9:00 PM', duration: '10 min'),
      RoutineStep(title: 'Someday', time: '', duration: '5 min'),
    ];

    expect(sortedByTime(steps).map((step) => step.title), [
      'Tea',
      'Dishes',
      'Read',
      'Someday',
    ]);
  });
}

import 'package:flutter/material.dart';

const defaultRoutineRiseTime = '07:00';
const defaultRoutineSleepTime = '22:30';

// Schedule times use "HH:mm"; step times use 12-hour text; durations use text
// like "15 min".

/// "21:30" → 21:30. Missing or broken parts become 0.
TimeOfDay parseTime24h(String value) {
  final parts = value.split(':');
  return TimeOfDay(
    hour: int.tryParse(parts.first) ?? 0,
    minute: int.tryParse(parts.length > 1 ? parts[1] : '0') ?? 0,
  );
}

/// 9:05 → "09:05".
String formatTime24h(TimeOfDay time) {
  final hour = time.hour.toString().padLeft(2, '0');
  final minute = time.minute.toString().padLeft(2, '0');
  return '$hour:$minute';
}

/// Parses the 12-hour format used by [RoutineStep], or legacy "HH:mm" values.
TimeOfDay parseRoutineTime(String value) {
  final match = RegExp(
    r'^(\d{1,2}):(\d{2})(?:\s*(AM|PM))?$',
    caseSensitive: false,
  ).firstMatch(value.trim());
  if (match == null) return parseTime24h(value);

  var hour = int.parse(match.group(1)!);
  final minute = int.parse(match.group(2)!);
  final period = match.group(3)?.toUpperCase();
  if (period != null) {
    hour = hour % 12 + (period == 'PM' ? 12 : 0);
  }
  return TimeOfDay(hour: hour, minute: minute);
}

/// Formats a time in the 12-hour format used by [RoutineStep].
String formatRoutineTime(TimeOfDay time) {
  final hour = time.hourOfPeriod == 0 ? 12 : time.hourOfPeriod;
  final minute = time.minute.toString().padLeft(2, '0');
  final period = time.period == DayPeriod.am ? 'AM' : 'PM';
  return '$hour:$minute $period';
}

/// Minutes since midnight, for comparing two times.
int minutesOfDay(TimeOfDay time) => time.hour * 60 + time.minute;

/// The first number in a duration text ("15 min" → 15), or null if there is none.
int? minutesInDuration(String duration) =>
    int.tryParse(RegExp(r'\d+').firstMatch(duration)?.group(0) ?? '');

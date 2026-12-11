/// One emergency unlock that ended a routine early (REST-156).
class RoutineUnlock {
  const RoutineUnlock({required this.date, required this.period});

  /// The routine day, e.g. "2026-12-11" (starts at 04:00, like the history).
  final String date;

  /// "morning" or "evening".
  final String period;

  Map<String, Object> toJson() => {'date': date, 'period': period};
}

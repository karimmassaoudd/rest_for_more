import '../../models/focus/focus_session_progress.dart';

/// Boundary between the Progress UI and its eventual persistent session data.
abstract class FocusProgressRepository {
  Future<List<FocusSessionProgress>> loadSessions();
}

/// Temporary presentation-only data used until focus-session history is saved.
/// Replace this repository with Sylvio's adapter; it never writes storage.
class SampleFocusProgressRepository implements FocusProgressRepository {
  const SampleFocusProgressRepository();

  @override
  Future<List<FocusSessionProgress>> loadSessions() async {
    final today = DateTime.now();
    DateTime day(int offset, int hour) =>
        DateTime(today.year, today.month, today.day + offset, hour);
    return [
      FocusSessionProgress(
        startedAt: day(0, 9),
        actualFocus: const Duration(minutes: 30),
        breakDuration: const Duration(minutes: 5),
        breaksTaken: 1,
        endReason: FocusSessionEndReason.completed,
        plannedDuration: const Duration(minutes: 30),
      ),
      FocusSessionProgress(
        startedAt: day(-1, 14),
        actualFocus: const Duration(minutes: 30),
        breakDuration: Duration.zero,
        breaksTaken: 0,
        endReason: FocusSessionEndReason.completed,
        plannedDuration: const Duration(minutes: 30),
      ),
      FocusSessionProgress(
        startedAt: day(-2, 10),
        actualFocus: const Duration(minutes: 45),
        breakDuration: const Duration(minutes: 5),
        breaksTaken: 1,
        endReason: FocusSessionEndReason.completed,
        plannedDuration: const Duration(minutes: 45),
      ),
      FocusSessionProgress(
        startedAt: day(-4, 16),
        actualFocus: const Duration(minutes: 35),
        breakDuration: Duration.zero,
        breaksTaken: 0,
        endReason: FocusSessionEndReason.stopped,
        plannedDuration: const Duration(minutes: 45),
      ),
      FocusSessionProgress(
        startedAt: day(-5, 11),
        actualFocus: const Duration(minutes: 40),
        breakDuration: const Duration(minutes: 5),
        breaksTaken: 1,
        endReason: FocusSessionEndReason.completed,
        plannedDuration: const Duration(minutes: 45),
      ),
    ];
  }
}

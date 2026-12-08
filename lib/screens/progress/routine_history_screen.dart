import 'package:flutter/material.dart';

import '../../models/focus/focus_session_progress.dart';
import '../../models/routines/routine_step.dart';
import '../../services/focus/focus_progress_repository.dart';
import '../../services/routines/routine_progress_storage.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_fonts.dart';
import '../../widgets/progress/focus_progress_widgets.dart';
import '../../widgets/progress/routine_calendar.dart';
import '../../services/DataLayer/data_manager.dart' as data_manager;

/// Existing /progress route, enhanced with focus history and routine history.
class RoutineHistoryScreen extends StatefulWidget {
  const RoutineHistoryScreen({
    super.key,
    this.storage = const RoutineProgressStorage(),
    this.focusRepository = const SavedFocusProgressRepository(),
  });
  final RoutineProgressStorage storage;
  final FocusProgressRepository focusRepository;
  @override
  State<RoutineHistoryScreen> createState() => _RoutineHistoryScreenState();
}

class _RoutineHistoryScreenState extends State<RoutineHistoryScreen> {
  late Future<List<RoutineDayRecord>> _routineHistory;
  late Future<List<FocusSessionProgress>> _focusHistory;
  late DateTime _month;
  late DateTime _selectedDay;

  @override
  void initState() {
    super.initState();
    final today = DateUtils.dateOnly(DateTime.now());
    _month = DateTime(today.year, today.month);
    _selectedDay = today;
    _load();
    // This tab stays alive in the background: reload whenever something
    // is saved (a focus session ends, a routine step is ticked, …).
    data_manager.saveFileChanges.addListener(_reload);
  }

  @override
  void dispose() {
    data_manager.saveFileChanges.removeListener(_reload);
    super.dispose();
  }

  void _load() {
    _routineHistory = widget.storage.loadHistory();
    _focusHistory = widget.focusRepository.loadSessions();
  }

  void _reload() {
    if (mounted) setState(_load);
  }

  @override
  Widget build(BuildContext context) {
    final palette = RoutinePalette.of(context);
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: FutureBuilder<List<FocusSessionProgress>>(
          future: _focusHistory,
          builder: (context, snapshot) {
            if (!snapshot.hasData) {
              return Center(
                child: CircularProgressIndicator(color: palette.accent),
              );
            }
            final sessions = snapshot.data!;
            final today = DateUtils.dateOnly(DateTime.now());
            final monday = today.subtract(Duration(days: today.weekday - 1));
            final weekly = sessions
                .where(
                  (session) =>
                      !session.startedAt.isBefore(monday) &&
                      session.startedAt.isBefore(
                        monday.add(const Duration(days: 7)),
                      ),
                )
                .toList();
            final selected = sessions
                .where(
                  (session) =>
                      DateUtils.isSameDay(session.startedAt, _selectedDay),
                )
                .toList();
            final recent = sessions.toList()
              ..sort((a, b) => b.startedAt.compareTo(a.startedAt));
            return ListView(
              padding: const EdgeInsets.fromLTRB(20, 16, 20, 116),
              children: [
                Text(
                  'Progress',
                  style: AppFonts.cormorant(
                    size: 32,
                    weight: FontWeight.w600,
                    color: palette.text,
                  ),
                ),
                Text(
                  'Make room for what matters.',
                  style: AppFonts.manrope(size: 12, color: palette.muted),
                ),
                const SizedBox(height: 24),
                _heading(context, 'Your focus overview'),
                const SizedBox(height: 10),
                FocusSummaryCard(sessions: weekly),
                const SizedBox(height: 24),
                _heading(context, 'Your week in focus'),
                const SizedBox(height: 10),
                WeeklyFocusChart(
                  sessions: weekly,
                  selectedDay: _selectedDay,
                  onSelected: (day) => setState(() => _selectedDay = day),
                ),
                const SizedBox(height: 24),
                _heading(context, 'Your focus calendar'),
                const SizedBox(height: 10),
                FocusCalendar(
                  month: _month,
                  sessions: sessions,
                  selectedDay: _selectedDay,
                  onMonth: (delta) => setState(
                    () => _month = DateTime(_month.year, _month.month + delta),
                  ),
                  onSelected: (day) => setState(() => _selectedDay = day),
                ),
                const SizedBox(height: 12),
                DailyFocusDetails(day: _selectedDay, sessions: selected),
                const SizedBox(height: 24),
                _heading(context, 'Recent focus sessions'),
                const SizedBox(height: 10),
                if (recent.isEmpty)
                  Text(
                    'No focus sessions saved yet.',
                    style: AppFonts.manrope(size: 14, color: palette.muted),
                  )
                else
                  ...recent
                      .take(8)
                      .map(
                        (session) => RecentFocusSessionCard(session: session),
                      ),
                const SizedBox(height: 20),
                _heading(context, 'Routine history'),
                const SizedBox(height: 10),
                FutureBuilder<List<RoutineDayRecord>>(
                  future: _routineHistory,
                  builder: (context, routineSnapshot) {
                    if (!routineSnapshot.hasData) {
                      return const SizedBox.shrink();
                    }
                    final records = {
                      for (final item in routineSnapshot.data!) item.date: item,
                    };
                    return RoutineCalendar(
                      month: _month,
                      records: records,
                      palette: palette,
                      onMonth: (delta) => setState(
                        () => _month = DateTime(
                          _month.year,
                          _month.month + delta,
                        ),
                      ),
                    );
                  },
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _heading(BuildContext context, String value) => Text(
    value,
    style: AppFonts.cormorant(
      size: 26,
      weight: FontWeight.w600,
      color: RoutinePalette.of(context).text,
    ),
  );
}

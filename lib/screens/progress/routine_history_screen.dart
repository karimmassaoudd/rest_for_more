import 'package:app_blocker/app_blocker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/progress/progress_overview.dart';
import '../../services/DataLayer/data_manager.dart' as data_manager;
import '../../services/focus/focus_progress_repository.dart';
import '../../services/focus/installed_apps_service.dart';
import '../../services/routines/routine_progress_storage.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_fonts.dart';
import '../../widgets/progress/progress_widgets.dart';

/// The Progress tab: focus sessions and routines together, week by week.
///
/// Top to bottom: a summary of the selected week, the week strip (focus
/// minutes and routines per day; tap a day), that day's routines and
/// focus sessions, the week's distractions, and a month calendar that
/// opens on request.
class RoutineHistoryScreen extends StatefulWidget {
  const RoutineHistoryScreen({
    super.key,
    this.storage = const RoutineProgressStorage(),
    this.focusRepository = const SavedFocusProgressRepository(),
  });

  /// Replaceable in tests.
  final RoutineProgressStorage storage;
  final FocusProgressRepository focusRepository;

  @override
  State<RoutineHistoryScreen> createState() => _RoutineHistoryScreenState();
}

class _RoutineHistoryScreenState extends State<RoutineHistoryScreen> {
  final _dayHeadingKey = GlobalKey();
  late Future<ProgressOverview> _overview;
  late DateTime _selectedDay;
  late DateTime _month;
  bool _monthOpen = false;

  /// Installed apps by package name, for the most tried apps.
  Map<String, AppInfo> _apps = const {};

  @override
  void initState() {
    super.initState();
    _selectedDay = _today;
    _month = DateTime(_selectedDay.year, _selectedDay.month);
    _load();
    // This tab stays alive in the background: reload whenever something
    // is saved (a focus session ends, a routine step is ticked, …).
    data_manager.saveFileChanges.addListener(_reload);
    _loadApps();
  }

  @override
  void dispose() {
    data_manager.saveFileChanges.removeListener(_reload);
    super.dispose();
  }

  DateTime get _today => ProgressOverview.dateOnly(DateTime.now());

  void _load() {
    _overview = _loadOverview();
  }

  Future<ProgressOverview> _loadOverview() async {
    final sessions = await widget.focusRepository.loadSessions();
    final routineDays = await widget.storage.loadHistory();
    return ProgressOverview(sessions: sessions, routineDays: routineDays);
  }

  void _reload() {
    if (mounted) setState(_load);
  }

  Future<void> _loadApps() async {
    try {
      final apps = await InstalledAppsService.getApps();
      if (!mounted) return;
      setState(() => _apps = {for (final app in apps) app.packageName: app});
    } catch (error) {
      debugPrint('Progress could not load app names: $error');
    }
  }

  /// Selects [day]; a day after today becomes today.
  void _selectDay(DateTime day) {
    final date = ProgressOverview.dateOnly(day);
    setState(() {
      _selectedDay = date.isAfter(_today) ? _today : date;
      _month = DateTime(_selectedDay.year, _selectedDay.month);
    });
  }

  /// A tap on a day; days after today can't be selected.
  void _tapDay(DateTime day) {
    if (!ProgressOverview.dateOnly(day).isAfter(_today)) _selectDay(day);
  }

  void _moveWeek(int weeks) => _selectDay(
    DateTime(
      _selectedDay.year,
      _selectedDay.month,
      _selectedDay.day + 7 * weeks,
    ),
  );

  /// From the month calendar: select the day and scroll up to it.
  void _selectFromMonth(DateTime day) {
    _tapDay(day);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      final dayHeading = _dayHeadingKey.currentContext;
      if (dayHeading != null) {
        Scrollable.ensureVisible(
          dayHeading,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeOut,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = RoutinePalette.of(context);
    return Scaffold(
      backgroundColor: palette.background,
      body: SafeArea(
        child: FutureBuilder<ProgressOverview>(
          future: _overview,
          builder: (context, snapshot) {
            final overview = snapshot.data;
            if (overview == null) {
              return Center(
                child: snapshot.hasError
                    ? Text(
                        'Could not load your progress.',
                        style: AppFonts.manrope(size: 14, color: palette.muted),
                      )
                    : CircularProgressIndicator(color: palette.accent),
              );
            }
            return _buildPage(overview, palette);
          },
        ),
      ),
    );
  }

  Widget _buildPage(ProgressOverview overview, RoutinePalette palette) {
    final today = _today;
    final week = overview.week(_selectedDay);
    final day = overview.day(_selectedDay);
    final nextMonday = DateTime(
      week.monday.year,
      week.monday.month,
      week.monday.day + 7,
    );
    final isCurrentWeek =
        !today.isBefore(week.monday) && today.isBefore(nextMonday);
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 16, 20, 116),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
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
          const SizedBox(height: 20),
          WeekSummaryCard(
            week: week,
            isCurrentWeek: isCurrentWeek,
            onPrevious: () => _moveWeek(-1),
            onNext: isCurrentWeek ? null : () => _moveWeek(1),
          ),
          const SizedBox(height: 24),
          _heading('Your week', palette),
          const SizedBox(height: 10),
          WeekStrip(week: week, selectedDay: _selectedDay, onSelected: _tapDay),
          const SizedBox(height: 24),
          KeyedSubtree(
            key: _dayHeadingKey,
            child: _heading(
              DateUtils.isSameDay(day.date, today)
                  ? 'Today'
                  : DateFormat.MMMMEEEEd().format(day.date),
              palette,
            ),
          ),
          const SizedBox(height: 10),
          DayCard(day: day),
          const SizedBox(height: 24),
          _heading('Distractions', palette),
          const SizedBox(height: 10),
          DistractionsCard(week: week, apps: _apps),
          const SizedBox(height: 16),
          _monthToggle(palette),
          if (_monthOpen) ...[
            const SizedBox(height: 10),
            MonthCalendar(
              month: _month,
              overview: overview,
              selectedDay: _selectedDay,
              onMonth: (delta) => setState(
                () => _month = DateTime(_month.year, _month.month + delta),
              ),
              onSelected: _selectFromMonth,
            ),
          ],
        ],
      ),
    );
  }

  Widget _monthToggle(RoutinePalette palette) => InkWell(
    borderRadius: BorderRadius.circular(17),
    onTap: () => setState(() => _monthOpen = !_monthOpen),
    child: Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(vertical: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: palette.border.withValues(alpha: .4)),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.calendar_month_outlined, size: 16, color: palette.text),
          const SizedBox(width: 8),
          Text(
            _monthOpen ? 'Hide month' : 'Show month',
            style: AppFonts.manrope(
              size: 13,
              weight: FontWeight.w600,
              color: palette.text,
            ),
          ),
          const SizedBox(width: 4),
          Icon(
            _monthOpen ? Icons.expand_less_rounded : Icons.expand_more_rounded,
            size: 18,
            color: palette.text,
          ),
        ],
      ),
    ),
  );

  Widget _heading(String value, RoutinePalette palette) => Text(
    value,
    style: AppFonts.cormorant(
      size: 26,
      weight: FontWeight.w600,
      color: palette.text,
    ),
  );
}

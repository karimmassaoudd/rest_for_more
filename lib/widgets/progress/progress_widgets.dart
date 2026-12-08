import 'package:app_blocker/app_blocker.dart';
import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/focus/focus_session_progress.dart';
import '../../models/progress/progress_overview.dart';
import '../../models/routines/routine_step.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_fonts.dart';

/// "25 min", "1h", "1h 5m".
String focusDuration(Duration value) {
  final hours = value.inHours;
  final minutes = value.inMinutes.remainder(60);
  if (hours == 0) return '$minutes min';
  return minutes == 0 ? '${hours}h' : '${hours}h ${minutes}m';
}

/// The card every block on the Progress page sits in.
class ProgressCard extends StatelessWidget {
  const ProgressCard({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: p.card,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: p.border.withValues(alpha: .28)),
      ),
      child: child,
    );
  }
}

/// A sun for the morning routine and a moon for the evening routine,
/// filled in when that whole routine was done that day.
class RoutineMarks extends StatelessWidget {
  const RoutineMarks({super.key, required this.day, this.size = 11});

  final ProgressDay day;
  final double size;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    Color colorFor(bool done) =>
        done ? p.text : p.border.withValues(alpha: .45);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          Icons.wb_sunny_rounded,
          size: size,
          color: colorFor(day.morningDone),
        ),
        const SizedBox(width: 2),
        Icon(
          Icons.nightlight_round,
          size: size,
          color: colorFor(day.eveningDone),
        ),
      ],
    );
  }
}

// ------------------------------------------------------------------
// Week summary
// ------------------------------------------------------------------

/// Focus time, routines and resisted distractions for one week, with
/// arrows to go to the week before or after.
class WeekSummaryCard extends StatelessWidget {
  const WeekSummaryCard({
    super.key,
    required this.week,
    required this.isCurrentWeek,
    required this.onPrevious,
    this.onNext,
  });

  final ProgressWeek week;
  final bool isCurrentWeek;
  final VoidCallback onPrevious;

  /// Null for the current week: there are no weeks after it yet.
  final VoidCallback? onNext;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final title = isCurrentWeek
        ? 'This week'
        : 'Week of ${DateFormat.MMMd().format(week.monday)}';
    return ProgressCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  title,
                  style: AppFonts.cormorant(
                    size: 23,
                    weight: FontWeight.w600,
                    color: p.text,
                  ),
                ),
              ),
              IconButton(
                onPressed: onPrevious,
                tooltip: 'Previous week',
                color: p.text,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              IconButton(
                onPressed: onNext,
                tooltip: 'Next week',
                color: p.text,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Row(
            children: [
              Expanded(
                child: _Tile(
                  value: focusDuration(week.focusTime),
                  label: 'Focus time',
                  detail:
                      '${week.completedSessions} of ${week.sessionCount} '
                      'sessions completed',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Tile(
                  value: '${week.morningsDone + week.eveningsDone} / 14',
                  label: 'Routines done',
                  detail:
                      'Morning ${week.morningsDone} · '
                      'Evening ${week.eveningsDone}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Icon(Icons.shield_outlined, size: 16, color: p.accent),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Resisted distractions ${week.resistedDistractions}×',
                  style: AppFonts.manrope(size: 13, color: p.text),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------
// Week strip
// ------------------------------------------------------------------

/// Monday to Sunday: focus minutes as bars, the routines as a sun and a
/// moon under each day. Tap a day to see it below.
class WeekStrip extends StatelessWidget {
  const WeekStrip({
    super.key,
    required this.week,
    required this.selectedDay,
    required this.onSelected,
  });

  final ProgressWeek week;
  final DateTime selectedDay;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final minutes = [for (final day in week.days) day.focusTime.inMinutes];
    final maxMinutes = minutes.fold(
      30,
      (max, value) => value > max ? value : max,
    );
    return ProgressCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 160,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                for (var i = 0; i < 7; i++)
                  Expanded(
                    child: _StripDay(
                      day: week.days[i],
                      minutes: minutes[i],
                      maxMinutes: maxMinutes,
                      selected: DateUtils.isSameDay(
                        week.days[i].date,
                        selectedDay,
                      ),
                      onTap: () => onSelected(week.days[i].date),
                    ),
                  ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Wrap(
            spacing: 14,
            runSpacing: 4,
            children: [
              _Legend(color: p.accent, label: 'Focus minutes'),
              const _IconLegend(
                icon: Icons.wb_sunny_rounded,
                label: 'Morning done',
              ),
              const _IconLegend(
                icon: Icons.nightlight_round,
                label: 'Evening done',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _StripDay extends StatelessWidget {
  const _StripDay({
    required this.day,
    required this.minutes,
    required this.maxMinutes,
    required this.selected,
    required this.onTap,
  });

  final ProgressDay day;
  final int minutes;
  final int maxMinutes;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final height = minutes == 0 ? 2.0 : 18 + 66 * minutes / maxMinutes;
    return InkWell(
      borderRadius: BorderRadius.circular(10),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 6),
        decoration: BoxDecoration(
          color: selected
              ? p.border.withValues(alpha: .18)
              : Colors.transparent,
          borderRadius: BorderRadius.circular(10),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            Text(
              '$minutes',
              style: AppFonts.montserrat(size: 9, color: p.muted),
            ),
            const SizedBox(height: 4),
            AnimatedContainer(
              duration: const Duration(milliseconds: 180),
              height: height,
              width: 18,
              decoration: BoxDecoration(
                color: minutes == 0
                    ? p.border.withValues(alpha: .45)
                    : p.accent,
                borderRadius: BorderRadius.circular(4),
              ),
            ),
            const SizedBox(height: 6),
            RoutineMarks(day: day),
            const SizedBox(height: 4),
            Text(
              DateFormat.E().format(day.date),
              style: AppFonts.montserrat(
                size: 9,
                weight: selected ? FontWeight.w700 : FontWeight.w400,
                color: selected ? p.text : p.muted,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// One day
// ------------------------------------------------------------------

/// One day: how far each routine got (with its steps), then that day's
/// focus sessions.
class DayCard extends StatelessWidget {
  const DayCard({super.key, required this.day});

  final ProgressDay day;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final routines = day.routines;
    return ProgressCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Routines'),
          if (routines == null)
            const _Muted('No routine steps ticked this day.')
          else ...[
            _RoutineRow(
              name: 'Morning',
              icon: Icons.wb_sunny_rounded,
              completed: routines.morningCompleted,
              total: routines.morningTotal,
              steps: routines.morningSteps,
            ),
            _RoutineRow(
              name: 'Evening',
              icon: Icons.nightlight_round,
              completed: routines.eveningCompleted,
              total: routines.eveningTotal,
              steps: routines.eveningSteps,
            ),
          ],
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 10),
            child: Divider(height: 1, color: p.border.withValues(alpha: .35)),
          ),
          _SectionLabel(
            day.sessions.isEmpty
                ? 'Focus sessions'
                : 'Focus sessions · ${focusDuration(day.focusTime)}',
          ),
          if (day.sessions.isEmpty)
            const _Muted('No focus sessions this day.')
          else
            for (final session in day.sessions) _SessionRow(session: session),
        ],
      ),
    );
  }
}

class _RoutineRow extends StatelessWidget {
  const _RoutineRow({
    required this.name,
    required this.icon,
    required this.completed,
    required this.total,
    required this.steps,
  });

  final String name;
  final IconData icon;
  final int completed;
  final int total;
  final List<RoutineStepResult> steps;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    if (total == 0) {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: 4),
        child: Row(
          children: [
            Icon(icon, size: 14, color: p.muted),
            const SizedBox(width: 8),
            Text(
              '$name: no steps',
              style: AppFonts.manrope(size: 13, color: p.muted),
            ),
          ],
        ),
      );
    }
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon, size: 14, color: p.text),
              const SizedBox(width: 8),
              SizedBox(
                width: 62,
                child: Text(
                  name,
                  style: AppFonts.manrope(
                    size: 13,
                    weight: FontWeight.w600,
                    color: p.text,
                  ),
                ),
              ),
              Expanded(
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(3),
                  child: LinearProgressIndicator(
                    value: completed / total,
                    minHeight: 6,
                    color: p.accent,
                    backgroundColor: p.border.withValues(alpha: .3),
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Text(
                '$completed/$total',
                style: AppFonts.montserrat(
                  size: 10,
                  weight: FontWeight.w600,
                  color: p.text,
                ),
              ),
            ],
          ),
          if (steps.isNotEmpty)
            Padding(
              padding: const EdgeInsets.only(top: 6, left: 22),
              child: Wrap(
                spacing: 6,
                runSpacing: 4,
                children: [for (final step in steps) _StepChip(step: step)],
              ),
            ),
        ],
      ),
    );
  }
}

class _StepChip extends StatelessWidget {
  const _StepChip({required this.step});

  final RoutineStepResult step;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final color = step.done ? p.text : p.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        color: step.done ? p.accent.withValues(alpha: .18) : Colors.transparent,
        border: Border.all(color: p.border.withValues(alpha: .4)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            step.done ? Icons.check_rounded : Icons.close_rounded,
            size: 11,
            color: color,
          ),
          const SizedBox(width: 3),
          Text(step.title, style: AppFonts.montserrat(size: 9, color: color)),
        ],
      ),
    );
  }
}

class _SessionRow extends StatelessWidget {
  const _SessionRow({required this.session});

  final FocusSessionProgress session;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final breaks = session.breaksTaken;
    final almost = session.emergencyUnlockCancels;
    final details = [
      focusDuration(session.actualFocus),
      if (breaks > 0) breaks == 1 ? '1 break' : '$breaks breaks',
      if (session.blockedAttemptsTotal > 0)
        'blocked apps tried ${session.blockedAttemptsTotal}×',
      if (almost > 0)
        almost == 1 ? '1 almost-unlock' : '$almost almost-unlocks',
      if (session.emergencyUnlocks > 0) 'emergency unlock',
    ].join(' · ');
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 6),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 48,
            child: Text(
              DateFormat.Hm().format(session.startedAt),
              style: AppFonts.montserrat(size: 10, color: p.muted),
            ),
          ),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  session.profileName.isEmpty
                      ? 'Focus session'
                      : session.profileName,
                  style: AppFonts.manrope(
                    size: 13,
                    weight: FontWeight.w700,
                    color: p.text,
                  ),
                ),
                Text(
                  details,
                  style: AppFonts.montserrat(size: 10, color: p.muted),
                ),
              ],
            ),
          ),
          const SizedBox(width: 8),
          _StatusChip(completed: session.completed),
        ],
      ),
    );
  }
}

class _StatusChip extends StatelessWidget {
  const _StatusChip({required this.completed});

  final bool completed;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final color = completed ? p.accent : p.muted;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: color.withValues(alpha: .6)),
      ),
      child: Text(
        completed ? 'Completed' : 'Stopped',
        style: AppFonts.montserrat(
          size: 9,
          weight: FontWeight.w700,
          color: color,
        ),
      ),
    );
  }
}

// ------------------------------------------------------------------
// Distractions
// ------------------------------------------------------------------

/// The week's most tried blocked apps, almost-unlocks and emergency
/// unlocks.
class DistractionsCard extends StatelessWidget {
  const DistractionsCard({super.key, required this.week, this.apps = const {}});

  final ProgressWeek week;

  /// Installed apps by package name, for names and icons. Empty while
  /// they load; app ids are shown until then.
  final Map<String, AppInfo> apps;

  @override
  Widget build(BuildContext context) {
    if (week.sessionCount == 0) {
      return const ProgressCard(
        child: _Muted('No focus sessions this week yet.'),
      );
    }
    final top = week.topBlockedApps();
    return ProgressCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const _SectionLabel('Most tried while blocked'),
          if (top.isEmpty)
            const _Muted("You didn't try to open a blocked app. Well done.")
          else
            for (final entry in top)
              _AppRow(
                app: apps[entry.key],
                packageName: entry.key,
                attempts: entry.value,
              ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _Tile(
                  value: '${week.almostUnlocks}',
                  label: 'Almost unlocked',
                  detail: 'Chose "Stay focused"',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _Tile(
                  value: '${week.emergencyUnlocks}',
                  label: 'Emergency unlocks',
                  detail: 'Ended a session early',
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AppRow extends StatelessWidget {
  const _AppRow({
    required this.app,
    required this.packageName,
    required this.attempts,
  });

  final AppInfo? app;
  final String packageName;
  final int attempts;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final icon = app?.icon;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          if (icon != null)
            Image.memory(icon, width: 22, height: 22)
          else
            Icon(Icons.apps_rounded, size: 22, color: p.muted),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              app?.appName ?? packageName.split('.').last,
              style: AppFonts.manrope(size: 13, color: p.text),
            ),
          ),
          Text(
            '$attempts×',
            style: AppFonts.manrope(
              size: 13,
              weight: FontWeight.w700,
              color: p.text,
            ),
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------
// Month
// ------------------------------------------------------------------

/// One month: focus and routines per day. Tap a day to select it.
class MonthCalendar extends StatelessWidget {
  const MonthCalendar({
    super.key,
    required this.month,
    required this.overview,
    required this.selectedDay,
    required this.onMonth,
    required this.onSelected,
  });

  final DateTime month;
  final DateTime selectedDay;
  final ProgressOverview overview;
  final ValueChanged<int> onMonth;
  final ValueChanged<DateTime> onSelected;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final leading = DateTime(month.year, month.month).weekday - 1;
    final count = DateUtils.getDaysInMonth(month.year, month.month);
    return ProgressCard(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => onMonth(-1),
                tooltip: 'Previous month',
                color: p.text,
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM().format(month),
                  textAlign: TextAlign.center,
                  style: AppFonts.cormorant(
                    size: 23,
                    weight: FontWeight.w600,
                    color: p.text,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => onMonth(1),
                tooltip: 'Next month',
                color: p.text,
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: [
              for (final weekday in const ['M', 'T', 'W', 'T', 'F', 'S', 'S'])
                Expanded(
                  child: Text(
                    weekday,
                    textAlign: TextAlign.center,
                    style: AppFonts.montserrat(size: 9, color: p.muted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leading + count,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 46,
            ),
            itemBuilder: (context, index) {
              if (index < leading) return const SizedBox.shrink();
              final day = overview.day(
                DateTime(month.year, month.month, index - leading + 1),
              );
              final selected = DateUtils.isSameDay(day.date, selectedDay);
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onSelected(day.date),
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    Container(
                      width: 27,
                      height: 27,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: selected ? p.accent : Colors.transparent,
                      ),
                      child: Text(
                        '${day.date.day}',
                        style: AppFonts.montserrat(
                          size: 10,
                          weight: FontWeight.w600,
                          color: selected ? p.buttonText : p.text,
                        ),
                      ),
                    ),
                    const SizedBox(height: 2),
                    SizedBox(
                      height: 9,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (day.sessions.isNotEmpty)
                            Container(
                              width: 5,
                              height: 5,
                              margin: const EdgeInsets.only(right: 2),
                              decoration: BoxDecoration(
                                shape: BoxShape.circle,
                                color: day.completedSessions > 0
                                    ? p.accent
                                    : AppColors.error,
                              ),
                            ),
                          if (day.routines != null)
                            RoutineMarks(day: day, size: 8),
                        ],
                      ),
                    ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 12,
            runSpacing: 4,
            alignment: WrapAlignment.center,
            children: [
              _Legend(color: p.accent, label: 'Focus completed'),
              const _Legend(color: AppColors.error, label: 'Focus stopped'),
              const _IconLegend(
                icon: Icons.wb_sunny_rounded,
                label: 'Morning done',
              ),
              const _IconLegend(
                icon: Icons.nightlight_round,
                label: 'Evening done',
              ),
            ],
          ),
        ],
      ),
    );
  }
}

// ------------------------------------------------------------------
// Small shared parts
// ------------------------------------------------------------------

class _Tile extends StatelessWidget {
  const _Tile({required this.value, required this.label, required this.detail});

  final String value;
  final String label;
  final String detail;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: p.border.withValues(alpha: .14),
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: AppFonts.montserrat(size: 9, color: p.muted)),
          Text(
            value,
            style: AppFonts.cormorant(
              size: 24,
              weight: FontWeight.w600,
              color: p.text,
            ),
          ),
          Text(detail, style: AppFonts.montserrat(size: 9, color: p.muted)),
        ],
      ),
    );
  }
}

class _SectionLabel extends StatelessWidget {
  const _SectionLabel(this.label);

  final String label;

  @override
  Widget build(BuildContext context) => Padding(
    padding: const EdgeInsets.only(bottom: 6),
    child: Text(
      label,
      style: AppFonts.montserrat(
        size: 10,
        weight: FontWeight.w700,
        color: RoutinePalette.of(context).muted,
      ),
    ),
  );
}

class _Muted extends StatelessWidget {
  const _Muted(this.text);

  final String text;

  @override
  Widget build(BuildContext context) => Text(
    text,
    style: AppFonts.manrope(size: 13, color: RoutinePalette.of(context).muted),
  );
}

class _Legend extends StatelessWidget {
  const _Legend({required this.color, required this.label});

  final Color color;
  final String label;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      Container(
        width: 7,
        height: 7,
        decoration: BoxDecoration(color: color, shape: BoxShape.circle),
      ),
      const SizedBox(width: 4),
      Text(
        label,
        style: AppFonts.montserrat(
          size: 8,
          color: RoutinePalette.of(context).muted,
        ),
      ),
    ],
  );
}

class _IconLegend extends StatelessWidget {
  const _IconLegend({required this.icon, required this.label});

  final IconData icon;
  final String label;

  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(icon, size: 10, color: p.text),
        const SizedBox(width: 4),
        Text(label, style: AppFonts.montserrat(size: 8, color: p.muted)),
      ],
    );
  }
}

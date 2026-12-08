import 'package:flutter/material.dart';
import 'package:intl/intl.dart';

import '../../models/focus/focus_session_progress.dart';
import '../../theme/app_colors.dart';
import '../../theme/app_fonts.dart';

String focusDuration(Duration value) {
  final hours = value.inHours;
  final minutes = value.inMinutes.remainder(60);
  return hours == 0
      ? '$minutes min'
      : minutes == 0
      ? '${hours}h'
      : '${hours}h ${minutes}m';
}

class FocusSummaryCard extends StatelessWidget {
  const FocusSummaryCard({super.key, required this.sessions});
  final List<FocusSessionProgress> sessions;
  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final total = sessions.fold(
      Duration.zero,
      (sum, item) => sum + item.actualFocus,
    );
    final completed = sessions.where((item) => item.completed).length;
    final average = sessions.isEmpty
        ? Duration.zero
        : Duration(minutes: total.inMinutes ~/ sessions.length);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Total focus time this week',
            style: AppFonts.montserrat(size: 10, color: p.muted),
          ),
          Row(
            children: [
              Expanded(
                child: Text(
                  focusDuration(total),
                  style: AppFonts.cormorant(
                    size: 32,
                    weight: FontWeight.w600,
                    color: p.text,
                  ),
                ),
              ),
              Text(
                'Break time excluded',
                style: AppFonts.montserrat(size: 8, color: p.muted),
              ),
            ],
          ),
          Divider(color: p.border.withValues(alpha: .35)),
          Row(
            children: [
              _Metric('$completed', 'Completed sessions only'),
              Container(
                height: 32,
                width: 1,
                color: p.border.withValues(alpha: .35),
              ),
              _Metric(focusDuration(average), 'Average per session'),
            ],
          ),
        ],
      ),
    );
  }
}

class WeeklyFocusChart extends StatelessWidget {
  const WeeklyFocusChart({
    super.key,
    required this.sessions,
    required this.selectedDay,
    required this.onSelected,
  });
  final List<FocusSessionProgress> sessions;
  final DateTime selectedDay;
  final ValueChanged<DateTime> onSelected;
  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final now = DateUtils.dateOnly(DateTime.now());
    final monday = now.subtract(Duration(days: now.weekday - 1));
    final minutes = List.generate(7, (i) {
      final date = monday.add(Duration(days: i));
      return sessions
          .where((s) => DateUtils.isSameDay(s.startedAt, date))
          .fold(0, (sum, s) => sum + s.actualFocus.inMinutes);
    });
    final maxMinutes = minutes.fold(
      30,
      (max, value) => value > max ? value : max,
    );
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Focus minutes · breaks excluded',
            style: AppFonts.montserrat(size: 10, color: p.muted),
          ),
          const SizedBox(height: 12),
          SizedBox(
            height: 126,
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: List.generate(7, (i) {
                final day = monday.add(Duration(days: i));
                final selected = DateUtils.isSameDay(day, selectedDay);
                final height = minutes[i] == 0
                    ? 2.0
                    : 18 + 66 * minutes[i] / maxMinutes;
                return Expanded(
                  child: InkWell(
                    borderRadius: BorderRadius.circular(8),
                    onTap: () => onSelected(day),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        Text(
                          '${minutes[i]}',
                          style: AppFonts.montserrat(size: 9, color: p.muted),
                        ),
                        const SizedBox(height: 4),
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 180),
                          height: height,
                          width: 20,
                          decoration: BoxDecoration(
                            color: selected
                                ? p.accent
                                : p.border.withValues(alpha: .62),
                            borderRadius: BorderRadius.circular(4),
                            border: selected
                                ? Border.all(
                                    color: p.text.withValues(alpha: .45),
                                  )
                                : null,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          DateFormat.E().format(day).substring(0, 3),
                          style: AppFonts.montserrat(size: 9, color: p.muted),
                        ),
                      ],
                    ),
                  ),
                );
              }),
            ),
          ),
        ],
      ),
    );
  }
}

class FocusCalendar extends StatelessWidget {
  const FocusCalendar({
    super.key,
    required this.month,
    required this.sessions,
    required this.selectedDay,
    required this.onMonth,
    required this.onSelected,
  });
  final DateTime month, selectedDay;
  final List<FocusSessionProgress> sessions;
  final ValueChanged<int> onMonth;
  final ValueChanged<DateTime> onSelected;
  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final leading = DateTime(month.year, month.month).weekday - 1;
    final count = DateUtils.getDaysInMonth(month.year, month.month);
    return _Card(
      child: Column(
        children: [
          Row(
            children: [
              IconButton(
                onPressed: () => onMonth(-1),
                icon: const Icon(Icons.chevron_left_rounded),
              ),
              Expanded(
                child: Text(
                  DateFormat.yMMMM().format(month),
                  textAlign: TextAlign.center,
                  style: AppFonts.cormorant(
                    size: 24,
                    weight: FontWeight.w600,
                    color: p.text,
                  ),
                ),
              ),
              IconButton(
                onPressed: () => onMonth(1),
                icon: const Icon(Icons.chevron_right_rounded),
              ),
            ],
          ),
          Row(
            children: ['M', 'T', 'W', 'T', 'F', 'S', 'S']
                .map(
                  (day) => Expanded(
                    child: Text(
                      day,
                      textAlign: TextAlign.center,
                      style: AppFonts.montserrat(size: 9, color: p.muted),
                    ),
                  ),
                )
                .toList(),
          ),
          const SizedBox(height: 6),
          GridView.builder(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            itemCount: leading + count,
            gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: 7,
              mainAxisExtent: 38,
            ),
            itemBuilder: (context, index) {
              if (index < leading) return const SizedBox();
              final date = DateTime(
                month.year,
                month.month,
                index - leading + 1,
              );
              final entries = sessions
                  .where((s) => DateUtils.isSameDay(s.startedAt, date))
                  .toList();
              final selected = DateUtils.isSameDay(date, selectedDay);
              return InkWell(
                borderRadius: BorderRadius.circular(20),
                onTap: () => onSelected(date),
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
                        '${date.day}',
                        style: AppFonts.montserrat(
                          size: 10,
                          weight: FontWeight.w600,
                          color: selected ? p.buttonText : p.text,
                        ),
                      ),
                    ),
                    if (entries.isNotEmpty)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          if (entries.any((s) => s.completed)) _Dot(p.accent),
                          if (entries.any((s) => !s.completed))
                            const _Dot(AppColors.error),
                        ],
                      ),
                  ],
                ),
              );
            },
          ),
          const SizedBox(height: 8),
          Wrap(
            spacing: 14,
            children: [
              _Legend('Completed', p.accent),
              const _Legend('Stopped', AppColors.error),
              _Legend('No sessions', p.border),
            ],
          ),
        ],
      ),
    );
  }
}

class DailyFocusDetails extends StatelessWidget {
  const DailyFocusDetails({
    super.key,
    required this.day,
    required this.sessions,
  });
  final DateTime day;
  final List<FocusSessionProgress> sessions;
  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final total = sessions.fold(
      Duration.zero,
      (sum, item) => sum + item.actualFocus,
    );
    final completed = sessions.where((s) => s.completed).length;
    final breaks = sessions.fold(0, (sum, item) => sum + item.breaksTaken);
    return _Card(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            DateFormat.MMMEd().format(day),
            style: AppFonts.cormorant(
              size: 23,
              weight: FontWeight.w600,
              color: p.text,
            ),
          ),
          const SizedBox(height: 8),
          Wrap(
            runSpacing: 10,
            children: [
              _Detail(focusDuration(total), 'Focus time'),
              _Detail('$completed', 'Completed'),
              _Detail('${sessions.length - completed}', 'Stopped'),
              _Detail('$breaks', 'Breaks taken'),
            ],
          ),
        ],
      ),
    );
  }
}

class RecentFocusSessionCard extends StatelessWidget {
  const RecentFocusSessionCard({super.key, required this.session});
  final FocusSessionProgress session;
  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    final done = session.completed;
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: _Card(
        child: Row(
          children: [
            Icon(
              done
                  ? Icons.check_circle_outline_rounded
                  : Icons.stop_circle_outlined,
              color: done ? p.accent : AppColors.error,
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    DateFormat.MMMd().add_jm().format(session.startedAt),
                    style: AppFonts.manrope(
                      size: 13,
                      weight: FontWeight.w700,
                      color: p.text,
                    ),
                  ),
                  Text(
                    [
                      if (session.profileName.isNotEmpty) session.profileName,
                      focusDuration(session.actualFocus),
                      session.breaksTaken == 1
                          ? '1 break'
                          : '${session.breaksTaken} breaks',
                    ].join(' · '),
                    style: AppFonts.montserrat(size: 10, color: p.muted),
                  ),
                ],
              ),
            ),
            Text(
              done ? 'Completed' : 'Stopped',
              style: AppFonts.montserrat(
                size: 10,
                weight: FontWeight.w700,
                color: done ? p.accent : AppColors.error,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _Card extends StatelessWidget {
  const _Card({required this.child});
  final Widget child;
  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    return Container(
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

class _Metric extends StatelessWidget {
  const _Metric(this.value, this.label);
  final String value, label;
  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    return Expanded(
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 2),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: AppFonts.cormorant(
                size: 23,
                weight: FontWeight.w600,
                color: p.text,
              ),
            ),
            Text(label, style: AppFonts.montserrat(size: 8, color: p.muted)),
          ],
        ),
      ),
    );
  }
}

class _Detail extends StatelessWidget {
  const _Detail(this.value, this.label);
  final String value, label;
  @override
  Widget build(BuildContext context) {
    final p = RoutinePalette.of(context);
    return SizedBox(
      width: 122,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            value,
            style: AppFonts.cormorant(
              size: 22,
              weight: FontWeight.w600,
              color: p.text,
            ),
          ),
          Text(label, style: AppFonts.montserrat(size: 9, color: p.muted)),
        ],
      ),
    );
  }
}

class _Dot extends StatelessWidget {
  const _Dot(this.color);
  final Color color;
  @override
  Widget build(BuildContext context) => Container(
    width: 4,
    height: 4,
    margin: const EdgeInsets.symmetric(horizontal: 1),
    decoration: BoxDecoration(color: color, shape: BoxShape.circle),
  );
}

class _Legend extends StatelessWidget {
  const _Legend(this.label, this.color);
  final String label;
  final Color color;
  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      _Dot(color),
      const SizedBox(width: 3),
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

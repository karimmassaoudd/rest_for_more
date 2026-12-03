import 'dart:async';
import 'package:flutter/material.dart';
import '../../models/routines/activity.dart';
import '../../models/routines/routine_time.dart';
import '../../services/routines/save_activities.dart';
import '../../theme/app_palette.dart';
import '../../widgets/common/rfm_app_bar.dart';
import '../../widgets/routines/activity_sheet.dart';
import '../../widgets/routines/activity_tile.dart';
import '../../widgets/routines/rise_time_card.dart';

/// Name of the wake-up activity; it always follows the chosen wake-up time
/// and is always shown last. Must match default_morning_activities.dart.
const _riseActivityName = 'Opstaan';

/// Editor for the morning routine (Settings → Edit routines):
/// set the wake-up time, and add, edit or delete morning activities.
///
/// Wake-up time and activity changes are persisted when the user saves.
class MorningPage extends StatefulWidget {
  /// Creates the morning routine editor page.
  const MorningPage({
    super.key,
    this.activitiesStorage = const SaveActivities(),
  });

  /// Replaceable in tests.
  final SaveActivities activitiesStorage;

  @override
  State<MorningPage> createState() => _MorningPageState();
}

class _MorningPageState extends State<MorningPage> {
  late List<Activity> _activities;
  String _riseTime =
      defaultRoutineSleepTime; //this time comes from the savefile/database
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _activities = widget.activitiesStorage.getActivities();
    unawaited(_loadRoutine());
  }

  /// Bedtime last, everything else by time.
  List<Activity> get _sortedActivities {
    final sorted = [..._activities];
    sorted.sort((a, b) {
      final aIsSleep = a.name == _riseActivityName;
      final bIsSleep = b.name == _riseActivityName;
      if (aIsSleep && !bIsSleep) return 1;
      if (!aIsSleep && bIsSleep) return -1;
      return a.time.compareTo(b.time);
    });
    return sorted;
  }

  // ------------------------------------------------------------------
  // Time of getting up
  // ------------------------------------------------------------------

  Future<void> _loadRoutine() async {
    try {
      final result = await Future.wait([
        widget.activitiesStorage.loadRoutineSleepTime(),
        widget.activitiesStorage.loadActivities(),
      ]);
      if (!mounted) return;
      setState(() {
        _riseTime = result[0] as String;
        _activities = result[1] as List<Activity>;
        _updateSleepActivityTime();
      });
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('opstaan tijd laden is mislukt: $error')),
      );
    }
  }

  Future<void> _chooseRiseTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: parseTime24h(_riseTime),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    setState(() {
      _riseTime = formatTime24h(time);
      _updateSleepActivityTime();
    });
  }

  /// Moves the "Slapen" activity to the chosen bedtime. Call inside setState.
  void _updateSleepActivityTime() {
    for (final activity in _activities) {
      if (activity.name == _riseActivityName) {
        activity.time = _riseTime;
        return;
      }
    }
  }

  Future<void> _saveRoutine() async {
    setState(() => _isSaving = true);
    try {
      await widget.activitiesStorage.saveRoutineSleepTime(_riseTime);
      await widget.activitiesStorage.saveActivities(_activities);
      if (!mounted) return;
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Routine opgeslagen.')));
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Routine opslaan is mislukt: $error')),
      );
    } finally {
      if (mounted) setState(() => _isSaving = false);
    }
  }

  // ------------------------------------------------------------------
  // Activities
  // ------------------------------------------------------------------

  /// Opens the add/edit sheet; returns the new activity, or null when cancelled.
  Future<Activity?> _openActivitySheet([Activity? activity]) {
    return showModalBottomSheet<Activity>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.background,
      builder: (_) => ActivitySheet(activity: activity, sleepTime: _riseTime),
    );
  }

  Future<void> _addActivity() async {
    final activity = await _openActivitySheet();
    if (activity != null && mounted) {
      setState(() => _activities.add(activity));
    }
  }

  Future<void> _editActivity(Activity source) async {
    final updated = await _openActivitySheet(source);
    if (updated != null && mounted) {
      setState(() {
        final index = _activities.indexOf(source);
        if (index != -1) _activities[index] = updated;
      });
    }
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const RfmAppBar(title: 'Ochtend'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(23, 17, 23, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    RiseTimeCard(riseTime: _riseTime, onEdit: _chooseRiseTime),
                    const SizedBox(height: 21),
                    Text(
                      'JOUW OCHTEND',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: context.palette.muted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final activity in _sortedActivities)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: ActivityTile(
                          activity: activity,
                          onEdit: () => _editActivity(activity),
                          onDelete: () =>
                              setState(() => _activities.remove(activity)),
                        ),
                      ),
                  ],
                ),
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(25, 3, 25, 10),
              child: Column(
                children: [
                  _OutlinedAction(
                    label: '+  Activiteit toevoegen',
                    onPressed: _addActivity,
                  ),
                  const SizedBox(height: 9),
                  _FilledAction(
                    label: _isSaving ? 'Opslaan...' : 'Routine opslaan',
                    onPressed: _isSaving ? null : _saveRoutine,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// "+ Activiteit toevoegen" button.
class _OutlinedAction extends StatelessWidget {
  const _OutlinedAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 39,
      width: double.infinity,
      child: OutlinedButton(onPressed: onPressed, child: Text(label)),
    );
  }
}

/// "Routine opslaan" button; disabled (null [onPressed]) while saving.
class _FilledAction extends StatelessWidget {
  const _FilledAction({required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 41,
      width: double.infinity,
      child: FilledButton(onPressed: onPressed, child: Text(label)),
    );
  }
}

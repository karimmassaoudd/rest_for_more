import 'dart:async';

import 'package:flutter/material.dart';

import '../../models/routines/routine_step.dart';
import '../../models/routines/routine_time.dart';
import '../../services/routines/routine_steps_storage.dart';
import '../../theme/app_palette.dart';
import '../../widgets/common/rfm_app_bar.dart';
import '../../widgets/routines/routine_step_sheet.dart';
import '../../widgets/routines/routine_step_tile.dart';
import '../../widgets/routines/sleep_time_card.dart';

/// Editor for the evening routine (Settings → Edit routines):
/// set the bedtime, and add, edit or delete evening routine steps.
///
/// Bedtime and step changes are persisted when the user saves.
class EveningPage extends StatefulWidget {
  /// Creates the evening routine editor page.
  const EveningPage({
    super.key,
    this.stepsStorage = const RoutineStepsStorage(
      period: RoutinePeriod.evening,
    ),
  });

  /// Replaceable in tests.
  final RoutineStepsStorage stepsStorage;

  @override
  State<EveningPage> createState() => _EveningPageState();
}

class _EveningPageState extends State<EveningPage> {
  late List<RoutineStep> _steps;
  late String _sleepTime;
  bool _isLoading = true;
  String? _loadError;
  bool _isSaving = false;

  @override
  void initState() {
    super.initState();
    _steps = widget.stepsStorage.getRoutineSteps();
    unawaited(_loadRoutine());
  }

  List<RoutineStep> get _sortedSteps {
    final sorted = [..._steps];
    sorted.sort(
      (a, b) =>
          minutesOfDay(parseRoutineTime(a.time))
              .compareTo(minutesOfDay(parseRoutineTime(b.time))),
    );
    return sorted;
  }

  // ------------------------------------------------------------------
  // Bedtime
  // ------------------------------------------------------------------

  Future<void> _loadRoutine() async {
    try {
      final sleepTime = await widget.stepsStorage.loadScheduleTime();
      final steps = await widget.stepsStorage.loadRoutineSteps();
      if (!mounted) return;
      setState(() {
        _sleepTime = sleepTime;
        _steps = steps;
        _isLoading = false;
        _loadError = null;
      });
    } catch (error) {
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadError = error.toString();
      });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Bedtijd laden is mislukt: $error')),
      );
    }
  }

  void _retryLoadRoutine() {
    setState(() {
      _isLoading = true;
      _loadError = null;
    });
    unawaited(_loadRoutine());
  }

  Future<void> _chooseSleepTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: parseTime24h(_sleepTime),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    setState(() {
      _sleepTime = formatTime24h(time);
    });
  }

  Future<void> _saveRoutine() async {
    setState(() => _isSaving = true);
    try {
      await widget.stepsStorage.saveScheduleTime(_sleepTime);
      await widget.stepsStorage.saveRoutineSteps(_steps);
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
  // Steps
  // ------------------------------------------------------------------

  /// Opens the add/edit sheet; returns the step, or null when cancelled.
  Future<RoutineStep?> _openStepSheet([RoutineStep? step]) {
    return showModalBottomSheet<RoutineStep>(
      context: context,
      isScrollControlled: true,
      backgroundColor: context.palette.background,
      builder: (_) => RoutineStepSheet(
        step: step,
        initialTime: _sleepTime,
        latestTime: _sleepTime,
      ),
    );
  }

  Future<void> _addStep() async {
    final step = await _openStepSheet();
    if (step != null && mounted) {
      setState(() => _steps.add(step));
    }
  }

  Future<void> _editStep(RoutineStep source) async {
    final updated = await _openStepSheet(source);
    if (updated != null && mounted) {
      setState(() {
        final index = _steps.indexOf(source);
        if (index != -1) _steps[index] = updated;
      });
    }
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    if (_isLoading || _loadError != null) {
      return Scaffold(
        body: SafeArea(
          child: Column(
            children: [
              const RfmAppBar(title: 'Avond'),
              Expanded(
                child: Center(
                  child: _loadError == null
                      ? const CircularProgressIndicator()
                      : Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Text('Bedtijd laden is mislukt.'),
                            const SizedBox(height: 12),
                            OutlinedButton(
                              onPressed: _retryLoadRoutine,
                              child: const Text('Opnieuw proberen'),
                            ),
                          ],
                        ),
                ),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      body: SafeArea(
        child: Column(
          children: [
            const RfmAppBar(title: 'Avond'),
            Expanded(
              child: SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(23, 17, 23, 10),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    SleepTimeCard(
                      sleepTime: _sleepTime,
                      onEdit: _chooseSleepTime,
                    ),
                    const SizedBox(height: 21),
                    Text(
                      'JOUW AVOND',
                      style: Theme.of(context).textTheme.labelSmall?.copyWith(
                        color: context.palette.muted,
                        fontSize: 9,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1.5,
                      ),
                    ),
                    const SizedBox(height: 8),
                    for (final step in _sortedSteps)
                      Padding(
                        padding: const EdgeInsets.only(bottom: 7),
                        child: RoutineStepTile(
                          step: step,
                          onEdit: () => _editStep(step),
                          onDelete: () => setState(() => _steps.remove(step)),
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
                    onPressed: _addStep,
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

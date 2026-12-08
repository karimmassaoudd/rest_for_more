import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../models/routines/routine_step.dart';
import '../../models/routines/routine_time.dart';
import '../../services/routines/routine_steps_storage.dart';
import '../../theme/app_fonts.dart';
import '../../theme/app_palette.dart';
import '../../widgets/common/confirm_dialog.dart';
import '../../widgets/common/rfm_app_bar.dart';
import '../../widgets/focus/timer_primary_button.dart';
import '../../widgets/routines/routine_step_dialog.dart';

enum _StepAction { edit, delete }

/// Editor for the morning or evening routine (Settings → Routines): the
/// wake-up time or bedtime, and the routine's steps.
///
/// Works like the Focus profile pages: changes stay on this page until
/// the user taps Save at the bottom (a reminder shows after each change),
/// and leaving with unsaved changes asks first. After saving, the page
/// closes with `true`.
///
/// Steps are kept in time order, here and on the routine screen. Morning
/// steps start at or after the wake-up time; evening steps start at or
/// before the bedtime.
class RoutineEditorScreen extends StatefulWidget {
  const RoutineEditorScreen({
    super.key,
    required this.period,
    this.stepsStorage,
  });

  final RoutinePeriod period;

  /// Replaceable in tests; by default the routine's own storage.
  final RoutineStepsStorage? stepsStorage;

  @override
  State<RoutineEditorScreen> createState() => _RoutineEditorScreenState();
}

class _RoutineEditorScreenState extends State<RoutineEditorScreen> {
  late final RoutineStepsStorage _storage =
      widget.stepsStorage ?? RoutineStepsStorage(period: widget.period);

  List<RoutineStep> _steps = const [];

  /// Wake-up time or bedtime, "HH:mm".
  String _scheduleTime = '';
  bool _isLoading = true;
  bool _loadFailed = false;
  bool _saving = false;
  bool _hasChanges = false;

  bool get _isMorning => widget.period == RoutinePeriod.morning;
  String get _timeLabel => _isMorning ? 'Wake-up time' : 'Bedtime';
  String get _routineName => _isMorning ? 'Morning routine' : 'Evening routine';

  @override
  void initState() {
    super.initState();
    unawaited(_load());
  }

  // ------------------------------------------------------------------
  // Loading
  // ------------------------------------------------------------------

  Future<void> _load() async {
    try {
      final time = await _storage.loadScheduleTime();
      final steps = await _storage.loadRoutineSteps();
      if (!mounted) return;
      setState(() {
        _scheduleTime = time;
        _steps = sortedByTime(steps);
        _isLoading = false;
        _loadFailed = false;
        _hasChanges = false;
      });
    } catch (error) {
      debugPrint('Loading the ${widget.period.name} routine failed: $error');
      if (!mounted) return;
      setState(() {
        _isLoading = false;
        _loadFailed = true;
      });
    }
  }

  void _retry() {
    setState(() {
      _isLoading = true;
      _loadFailed = false;
    });
    unawaited(_load());
  }

  // ------------------------------------------------------------------
  // Changes (kept on the page until Save)
  // ------------------------------------------------------------------

  /// True when [step] starts before the wake-up time (morning) or after
  /// the bedtime (evening), e.g. after the time was changed.
  bool _isOutOfRange(RoutineStep step) {
    if (step.time.trim().isEmpty || _scheduleTime.isEmpty) return false;
    final start = minutesOfDay(parseRoutineTime(step.time));
    final limit = minutesOfDay(parseTime24h(_scheduleTime));
    return _isMorning ? start < limit : start > limit;
  }

  /// Applies [update] and reminds the user to save.
  void _change(VoidCallback update, String message) {
    setState(() {
      update();
      _hasChanges = true;
    });
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          content: Text('$message Tap Save when your routine is ready.'),
        ),
      );
  }

  Future<void> _chooseScheduleTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: parseTime24h(_scheduleTime),
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time == null || !mounted) return;
    final value = formatTime24h(time);
    if (value == _scheduleTime) return;
    _change(() => _scheduleTime = value, '$_timeLabel set to $value.');
  }

  Future<RoutineStep?> _openStepDialog([RoutineStep? step]) {
    return showRoutineStepDialog(
      context,
      step: step,
      initialTime: _scheduleTime,
      earliestTime: _isMorning ? _scheduleTime : null,
      latestTime: _isMorning ? null : _scheduleTime,
      existingTitles: {
        for (final other in _steps)
          if (!identical(other, step)) other.title,
      },
    );
  }

  Future<void> _addStep() async {
    final step = await _openStepDialog();
    if (step == null || !mounted) return;
    _change(
      () => _steps = sortedByTime([..._steps, step]),
      '"${step.title}" added.',
    );
  }

  Future<void> _editStep(RoutineStep original) async {
    final updated = await _openStepDialog(original);
    if (updated == null || !mounted) return;
    _change(
      () => _steps = sortedByTime([
        for (final step in _steps) identical(step, original) ? updated : step,
      ]),
      '"${updated.title}" changed.',
    );
  }

  void _deleteStep(RoutineStep deleted) {
    _change(
      () => _steps = [
        for (final step in _steps)
          if (!identical(step, deleted)) step,
      ],
      '"${deleted.title}" removed.',
    );
  }

  // ------------------------------------------------------------------
  // Saving and leaving
  // ------------------------------------------------------------------

  Future<void> _save() async {
    if (_saving) return;
    final messenger = ScaffoldMessenger.of(context);

    final outOfRange = _steps.where(_isOutOfRange).length;
    if (outOfRange > 0) {
      final steps = outOfRange == 1
          ? '1 step starts'
          : '$outOfRange steps start';
      final where = _isMorning
          ? 'before your wake-up time'
          : 'after your bedtime';
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          SnackBar(content: Text('$steps $where. Change the time first.')),
        );
      return;
    }

    setState(() => _saving = true);
    try {
      await _storage.saveScheduleTime(_scheduleTime);
      await _storage.saveRoutineSteps(_steps);
      if (!mounted) return;
      setState(() {
        _saving = false;
        _hasChanges = false;
      });
      _close(saved: true);
    } catch (error) {
      debugPrint('Saving the ${widget.period.name} routine failed: $error');
      if (!mounted) return;
      setState(() => _saving = false);
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(
          const SnackBar(
            content: Text("Couldn't save your changes. Try again."),
          ),
        );
    }
  }

  /// Back arrow or Android back: asks first when there are unsaved changes.
  Future<void> _leave() async {
    if (_hasChanges) {
      final discard = await showConfirmDialog(
        context,
        title: 'Discard changes?',
        message:
            "Your changes to the ${_routineName.toLowerCase()} aren't saved.",
        confirmLabel: 'Discard',
        destructive: true,
      );
      if (!discard || !mounted) return;
      setState(() => _hasChanges = false);
    }
    _close(saved: false);
  }

  /// Back to Settings → Routines with [saved] as the result, or Home when
  /// there's nothing to go back to.
  void _close({required bool saved}) {
    final messenger = ScaffoldMessenger.of(context)..hideCurrentSnackBar();
    final navigator = Navigator.of(context);
    if (navigator.canPop()) {
      navigator.pop(saved);
    } else if (saved) {
      messenger.showSnackBar(SnackBar(content: Text('$_routineName saved')));
    } else {
      GoRouter.maybeOf(context)?.go('/');
    }
  }

  // ------------------------------------------------------------------
  // UI
  // ------------------------------------------------------------------

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: !_hasChanges,
      onPopInvokedWithResult: (didPop, _) {
        if (didPop) {
          ScaffoldMessenger.of(context).hideCurrentSnackBar();
        } else {
          unawaited(_leave());
        }
      },
      child: Scaffold(
        appBar: rfmScaffoldAppBar(
          title: _routineName,
          onBack: () => unawaited(_leave()),
        ),
        // Save at the bottom, like on the Focus profile pages.
        bottomNavigationBar: _isLoading || _loadFailed
            ? null
            : SafeArea(
                child: Padding(
                  padding: const EdgeInsets.fromLTRB(24, 8, 24, 16),
                  child: TimerPrimaryButton(
                    key: const Key('routine-editor-save'),
                    label: _saving ? 'Saving...' : 'Save',
                    onPressed: _saving ? null : _save,
                  ),
                ),
              ),
        body: _buildBody(),
      ),
    );
  }

  Widget _buildBody() {
    if (_isLoading) return const Center(child: CircularProgressIndicator());
    if (_loadFailed) {
      return Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              "Couldn't load this routine.",
              style: AppFonts.manrope(size: 14, color: context.palette.muted),
            ),
            const SizedBox(height: 12),
            OutlinedButton(onPressed: _retry, child: const Text('Try again')),
          ],
        ),
      );
    }
    final palette = context.palette;
    return ListView(
      padding: const EdgeInsets.symmetric(vertical: 10),
      children: [
        Card(
          key: const Key('routine-schedule-time'),
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: Icon(
              _isMorning
                  ? Icons.wb_twilight_rounded
                  : Icons.nights_stay_rounded,
            ),
            title: Text(_timeLabel),
            subtitle: Text(
              _isMorning
                  ? 'Steps start at or after this time'
                  : 'Steps start at or before this time',
            ),
            trailing: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Text(
                  _scheduleTime,
                  style: AppFonts.cormorant(
                    size: 26,
                    weight: FontWeight.w600,
                    color: palette.text,
                  ),
                ),
                const SizedBox(width: 8),
                Icon(Icons.edit_outlined, size: 20, color: palette.muted),
              ],
            ),
            onTap: _chooseScheduleTime,
          ),
        ),
        Padding(
          padding: const EdgeInsets.fromLTRB(20, 18, 20, 4),
          child: Text(
            _isMorning ? 'Your morning' : 'Your evening',
            style: AppFonts.cormorant(
              size: 22,
              weight: FontWeight.w600,
              color: palette.text,
            ),
          ),
        ),
        if (_steps.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 12),
            child: Text(
              'No steps yet. Add your first step below.',
              textAlign: TextAlign.center,
              style: AppFonts.manrope(size: 14, color: palette.muted),
            ),
          )
        else
          for (final step in _steps) _buildStepCard(step),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          clipBehavior: Clip.antiAlias,
          child: ListTile(
            key: const Key('routine-add-step'),
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: const Icon(Icons.add),
            title: const Text('Add step'),
            onTap: _addStep,
          ),
        ),
      ],
    );
  }

  Widget _buildStepCard(RoutineStep step) {
    final palette = context.palette;
    final outOfRange = _isOutOfRange(step);
    final time = step.time.trim().isEmpty
        ? '--:--'
        : formatTime24h(parseRoutineTime(step.time));
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      clipBehavior: Clip.antiAlias,
      child: ListTile(
        contentPadding: const EdgeInsets.only(
          left: 16,
          right: 4,
          top: 4,
          bottom: 4,
        ),
        leading: SizedBox(
          width: 48,
          child: Align(
            alignment: Alignment.centerLeft,
            child: Text(
              time,
              style: AppFonts.montserrat(
                size: 13,
                weight: FontWeight.w700,
                color: palette.text,
              ),
            ),
          ),
        ),
        title: Text(step.title),
        subtitle: outOfRange
            ? Text(
                _isMorning
                    ? '${step.duration} · starts before wake-up'
                    : '${step.duration} · starts after bedtime',
                style: TextStyle(color: Theme.of(context).colorScheme.error),
              )
            : Text(step.duration),
        trailing: PopupMenuButton<_StepAction>(
          tooltip: 'More',
          icon: Icon(Icons.more_vert, color: palette.muted),
          onSelected: (action) {
            if (action == _StepAction.edit) unawaited(_editStep(step));
            if (action == _StepAction.delete) _deleteStep(step);
          },
          itemBuilder: (context) => const [
            PopupMenuItem(
              value: _StepAction.edit,
              child: Row(
                children: [
                  Icon(Icons.edit_outlined, size: 18),
                  SizedBox(width: 10),
                  Text('Edit'),
                ],
              ),
            ),
            PopupMenuItem(
              value: _StepAction.delete,
              child: Row(
                children: [
                  Icon(Icons.delete_outline, size: 18),
                  SizedBox(width: 10),
                  Text('Delete'),
                ],
              ),
            ),
          ],
        ),
        onTap: () => _editStep(step),
      ),
    );
  }
}

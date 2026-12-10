import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/routines/routine_step.dart';
import '../../models/routines/routine_step_icon.dart';
import '../../models/routines/routine_time.dart';
import '../common/icon_picker_dialog.dart';

/// Shows the add/edit step box in the middle of the screen, like "Enter
/// profile name". Returns the step, or null when cancelled.
Future<RoutineStep?> showRoutineStepDialog(
  BuildContext context, {
  RoutineStep? step,
  required String initialTime,
  String? earliestTime,
  String? latestTime,
  Set<String> existingTitles = const {},
}) {
  return showDialog<RoutineStep>(
    context: context,
    builder: (_) => RoutineStepDialog(
      step: step,
      initialTime: initialTime,
      earliestTime: earliestTime,
      latestTime: latestTime,
      existingTitles: existingTitles,
    ),
  );
}

/// Name, start time and minutes of one routine step.
///
/// Problems (missing name, wrong time, a name that's already used) show
/// inside the dialog, above the buttons.
class RoutineStepDialog extends StatefulWidget {
  const RoutineStepDialog({
    super.key,
    this.step,
    required this.initialTime,
    this.earliestTime,
    this.latestTime,
    this.existingTitles = const {},
  });

  /// Null when adding a new step.
  final RoutineStep? step;

  /// "HH:mm", used for new steps or when an existing step has no saved time.
  final String initialTime;

  /// "HH:mm"; if set, the step must start at this time or later
  /// (the morning routine: the wake-up time).
  final String? earliestTime;

  /// "HH:mm"; if set, the step must start at this time or earlier
  /// (the evening routine: the bedtime).
  final String? latestTime;

  /// Names of the routine's other steps. Progress is saved by name, so
  /// two steps can't share one (upper/lower case doesn't count).
  final Set<String> existingTitles;

  @override
  State<RoutineStepDialog> createState() => _RoutineStepDialogState();
}

class _RoutineStepDialogState extends State<RoutineStepDialog> {
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  late TimeOfDay _selectedTime;
  String? _error;

  /// Key of the picked icon, or null to guess from the name.
  String? _icon;

  bool get _isEditing => widget.step != null;

  @override
  void initState() {
    super.initState();
    final step = widget.step;
    _icon = step?.icon;
    _titleController = TextEditingController(text: step?.title ?? '');
    // "15 min" → "15"; new steps start at 10 minutes.
    _durationController = TextEditingController(
      text: step == null ? '10' : step.duration.split(' ').first,
    );
    final savedTime = step?.time.trim();
    _selectedTime = savedTime == null || savedTime.isEmpty
        ? parseTime24h(widget.initialTime)
        : parseRoutineTime(savedTime);
  }

  @override
  void dispose() {
    _titleController.dispose();
    _durationController.dispose();
    super.dispose();
  }

  void _clearError() {
    if (_error != null) setState(() => _error = null);
  }

  Future<void> _chooseTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time != null) {
      setState(() {
        _selectedTime = time;
        _error = null;
      });
    }
  }

  Future<void> _chooseIcon() async {
    final key = await showIconPickerDialog(context, selected: _icon);
    if (key != null) setState(() => _icon = key);
  }

  /// Checks the input and closes the dialog with the step.
  void _submit() {
    final title = _titleController.text.trim();
    final minutes = int.tryParse(_durationController.text.trim());
    final start = minutesOfDay(_selectedTime);
    final earliest = widget.earliestTime;
    final latest = widget.latestTime;

    String? error;
    if (title.isEmpty || minutes == null || minutes <= 0) {
      error = 'Enter a name and a duration.';
    } else if (widget.existingTitles.any(
      (other) => other.toLowerCase() == title.toLowerCase(),
    )) {
      error = 'You already have a step called "$title".';
    } else if (earliest != null &&
        start < minutesOfDay(parseTime24h(earliest))) {
      error = 'Morning steps start at or after your wake-up time ($earliest).';
    } else if (latest != null && start > minutesOfDay(parseTime24h(latest))) {
      error = 'Evening steps start at or before your bedtime ($latest).';
    }
    if (error != null) {
      setState(() => _error = error);
      return;
    }

    Navigator.of(context).pop(
      RoutineStep(
        time: formatRoutineTime(_selectedTime),
        title: title,
        duration: '$minutes min',
        isCompleted: widget.step?.isCompleted ?? false,
        icon: _icon,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final error = _error;
    return AlertDialog(
      title: Text(_isEditing ? 'Edit step' : 'New step'),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              // Also redraws the icon guessed from the name.
              onChanged: (_) => setState(() => _error = null),
              decoration: const InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Lay out clothes',
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              key: const Key('routine-step-icon-field'),
              onTap: _chooseIcon,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Icon'),
                child: Row(
                  children: [
                    Icon(
                      iconForStep(
                        RoutineStep(
                          title: _titleController.text,
                          time: '',
                          duration: '',
                          icon: _icon,
                        ),
                      ),
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Text(_icon == null ? 'Choose an icon' : 'Tap to change'),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              onTap: _chooseTime,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Start time'),
                child: Text(formatTime24h(_selectedTime)),
              ),
            ),
            const SizedBox(height: 12),
            TextField(
              controller: _durationController,
              keyboardType: TextInputType.number,
              inputFormatters: [FilteringTextInputFormatter.digitsOnly],
              onChanged: (_) => _clearError(),
              decoration: const InputDecoration(
                labelText: 'Duration (minutes)',
              ),
            ),
            if (error != null)
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: Text(
                  error,
                  style: TextStyle(
                    color: Theme.of(context).colorScheme.error,
                    fontSize: 13,
                  ),
                ),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        TextButton(
          onPressed: _submit,
          child: Text(_isEditing ? 'Save' : 'Add'),
        ),
      ],
    );
  }
}

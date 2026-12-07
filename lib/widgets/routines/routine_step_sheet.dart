import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/routines/routine_step.dart';
import '../../models/routines/routine_time.dart';
import '../../theme/app_palette.dart';

/// Bottom sheet to add a routine step or edit [step].
///
/// Closes with the new [RoutineStep], or nothing when dismissed.
class RoutineStepSheet extends StatefulWidget {
  const RoutineStepSheet({
    super.key,
    this.step,
    required this.initialTime,
    this.latestTime,
  });

  /// Null when adding a new step.
  final RoutineStep? step;

  /// "HH:mm", used for new steps or when an existing step has no saved time.
  final String initialTime;

  /// "HH:mm"; if supplied, a step must start no later than this time.
  final String? latestTime;

  @override
  State<RoutineStepSheet> createState() => _RoutineStepSheetState();
}

class _RoutineStepSheetState extends State<RoutineStepSheet> {
  late final TextEditingController _titleController;
  late final TextEditingController _durationController;
  late TimeOfDay _selectedTime;

  bool get _isEditing => widget.step != null;

  @override
  void initState() {
    super.initState();
    final step = widget.step;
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

  Future<void> _chooseTime() async {
    final time = await showTimePicker(
      context: context,
      initialTime: _selectedTime,
      builder: (context, child) => MediaQuery(
        data: MediaQuery.of(context).copyWith(alwaysUse24HourFormat: true),
        child: child!,
      ),
    );
    if (time != null) setState(() => _selectedTime = time);
  }

  /// Checks the input and closes the sheet with the edited routine step.
  void _submit() {
    final title = _titleController.text.trim();
    final minutes = int.tryParse(_durationController.text.trim());

    if (title.isEmpty || minutes == null || minutes <= 0) {
      _showError('Vul een naam en geldig aantal minuten in.');
      return;
    }
    final latestTime = widget.latestTime;
    if (latestTime != null &&
        minutesOfDay(_selectedTime) > minutesOfDay(parseTime24h(latestTime))) {
      _showError('De activiteit moet om $latestTime of eerder beginnen.');
      return;
    }

    Navigator.pop(
      context,
      RoutineStep(
        time: formatRoutineTime(_selectedTime),
        title: title,
        duration: '$minutes min',
        isCompleted: widget.step?.isCompleted ?? false,
      ),
    );
  }

  void _showError(String message) {
    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Padding(
      // Moves up with the keyboard.
      padding: EdgeInsets.fromLTRB(
        23,
        16,
        23,
        16 + MediaQuery.viewInsetsOf(context).bottom,
      ),
      child: SingleChildScrollView(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Drag handle.
            Center(
              child: Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
            const SizedBox(height: 19),
            Text(
              _isEditing ? 'Activiteit bewerken' : 'Nieuwe activiteit',
              style: TextStyle(
                color: palette.text,
                fontSize: 18,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 18),
            TextField(
              controller: _titleController,
              autofocus: true,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Naam',
                hintText: 'Bijvoorbeeld: Kleding klaarleggen',
              ),
            ),
            const SizedBox(height: 12),
            Row(
              children: [
                Expanded(
                  child: InkWell(
                    onTap: _chooseTime,
                    borderRadius: BorderRadius.circular(12),
                    child: InputDecorator(
                      decoration: const InputDecoration(labelText: 'Tijdstip'),
                      child: Text(formatTime24h(_selectedTime)),
                    ),
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: TextField(
                    controller: _durationController,
                    keyboardType: TextInputType.number,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                    decoration: const InputDecoration(
                      labelText: 'Minuten',
                      suffixText: 'min',
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submit,
                style: FilledButton.styleFrom(
                  backgroundColor: palette.accent,
                  foregroundColor: palette.onAccent,
                  padding: const EdgeInsets.symmetric(vertical: 13),
                ),
                child: Text(
                  _isEditing ? 'Wijzigingen opslaan' : 'Activiteit toevoegen',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

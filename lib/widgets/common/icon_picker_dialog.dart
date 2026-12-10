import 'package:flutter/material.dart';

import '../../models/app_icons.dart';
import '../../theme/app_palette.dart';

/// Shows all [pickableIcons] in a dialog. Returns the chosen key, or null
/// when cancelled. [selected] is highlighted.
Future<String?> showIconPickerDialog(BuildContext context, {String? selected}) {
  return showDialog<String>(
    context: context,
    builder: (_) => IconPickerDialog(selected: selected),
  );
}

/// A grid of icons; tapping one closes the dialog with its key.
class IconPickerDialog extends StatelessWidget {
  const IconPickerDialog({super.key, this.selected});

  final String? selected;

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: const Text('Pick an icon'),
      content: SingleChildScrollView(
        child: Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            for (final entry in pickableIcons.entries)
              _IconChoice(
                key: Key('icon-${entry.key}'),
                icon: entry.value,
                selected: entry.key == selected,
                onTap: () => Navigator.of(context).pop(entry.key),
              ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
      ],
    );
  }
}

class _IconChoice extends StatelessWidget {
  const _IconChoice({
    super.key,
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final shape = RoundedRectangleBorder(
      borderRadius: BorderRadius.circular(12),
      side: BorderSide(
        color: selected ? palette.accent : palette.border.withValues(alpha: .4),
        width: selected ? 2 : 1,
      ),
    );
    return Material(
      color: selected ? palette.accent.withValues(alpha: .25) : palette.surface,
      shape: shape,
      child: InkWell(
        customBorder: shape,
        onTap: onTap,
        child: SizedBox(
          width: 48,
          height: 48,
          child: Icon(icon, color: palette.text),
        ),
      ),
    );
  }
}

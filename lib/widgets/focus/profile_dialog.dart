import 'package:flutter/material.dart';

import '../../models/app_icons.dart';
import '../common/icon_picker_dialog.dart';

/// Name and icon key of a focus profile, from [showProfileDialog].
typedef ProfileDetails = ({String name, String? icon});

/// Dialog to create or edit a focus profile: its name and its icon.
/// Returns what was entered, or null when cancelled. The icon is the
/// picked key, or [initialIcon] when nothing new was picked.
Future<ProfileDetails?> showProfileDialog(
  BuildContext context, {
  required String title,
  required String confirmLabel,
  String initialName = '',
  String? initialIcon,
  IconData fallbackIcon = Icons.notes,
  bool nameLocked = false,
}) {
  return showDialog<ProfileDetails>(
    context: context,
    builder: (_) => ProfileDialog(
      title: title,
      confirmLabel: confirmLabel,
      initialName: initialName,
      initialIcon: initialIcon,
      fallbackIcon: fallbackIcon,
      nameLocked: nameLocked,
    ),
  );
}

class ProfileDialog extends StatefulWidget {
  const ProfileDialog({
    super.key,
    required this.title,
    required this.confirmLabel,
    this.initialName = '',
    this.initialIcon,
    this.fallbackIcon = Icons.notes,
    this.nameLocked = false,
  });

  final String title;
  final String confirmLabel;
  final String initialName;

  /// Key of the icon picked before, or null.
  final String? initialIcon;

  /// Shown while no icon is picked (the profile's built-in icon).
  final IconData fallbackIcon;

  /// Built-in profiles can change their icon but not their name.
  final bool nameLocked;

  @override
  State<ProfileDialog> createState() => _ProfileDialogState();
}

class _ProfileDialogState extends State<ProfileDialog> {
  late final _nameController = TextEditingController(text: widget.initialName);
  late String? _icon = widget.initialIcon;
  String? _error;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _chooseIcon() async {
    final key = await showIconPickerDialog(context, selected: _icon);
    if (key != null) setState(() => _icon = key);
  }

  void _submit() {
    final name = _nameController.text.trim();
    if (name.isEmpty) {
      setState(() => _error = 'Enter a name.');
      return;
    }
    Navigator.of(context).pop((name: name, icon: _icon));
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.title),
      content: SingleChildScrollView(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            TextField(
              controller: _nameController,
              autofocus: !widget.nameLocked,
              enabled: !widget.nameLocked,
              textCapitalization: TextCapitalization.sentences,
              onChanged: (_) {
                if (_error != null) setState(() => _error = null);
              },
              decoration: InputDecoration(
                labelText: 'Name',
                hintText: 'e.g. Study',
                helperText: widget.nameLocked
                    ? 'Built-in profiles keep their name.'
                    : null,
                errorText: _error,
              ),
            ),
            const SizedBox(height: 12),
            InkWell(
              key: const Key('profile-icon-field'),
              onTap: _chooseIcon,
              borderRadius: BorderRadius.circular(12),
              child: InputDecorator(
                decoration: const InputDecoration(labelText: 'Icon'),
                child: Row(
                  children: [
                    Icon(pickableIcon(_icon) ?? widget.fallbackIcon, size: 22),
                    const SizedBox(width: 10),
                    const Text('Tap to choose'),
                  ],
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
        TextButton(onPressed: _submit, child: Text(widget.confirmLabel)),
      ],
    );
  }
}

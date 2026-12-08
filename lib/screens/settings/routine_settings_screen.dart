import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../widgets/common/rfm_app_bar.dart';

/// Opens a routine editor and says so when it was saved, like "Blocked
/// apps updated successfully" on the Focus profile pages.
Future<void> _openEditor(BuildContext context, String path, String name) async {
  final saved = await context.push<bool>(path);
  if (saved == true && context.mounted) {
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text('$name updated')));
  }
}

/// The routines, opened from Settings → Edit routines; works like
/// Focus profiles.
///
/// Morning opens the morning editor (wake-up time and activities);
/// Evening opens the evening editor (bedtime and activities).
class RoutineSettingsScreen extends StatelessWidget {
  const RoutineSettingsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: rfmScaffoldAppBar(title: 'Routines'),
      body: ListView(
        padding: const EdgeInsets.symmetric(vertical: 10),
        children: [
          _RoutineTile(
            icon: Icons.wb_twilight_rounded,
            title: 'Morning routine',
            subtitle: 'Steps to start your day',
            onTap: () => _openEditor(
              context,
              '/settings/routines/morning',
              'Morning routine',
            ),
          ),
          _RoutineTile(
            icon: Icons.nights_stay_rounded,
            title: 'Evening routine',
            subtitle: 'Bedtime and evening activities',
            onTap: () => _openEditor(
              context,
              '/settings/routines/evening',
              'Evening routine',
            ),
          ),
        ],
      ),
    );
  }
}

/// One row, styled like a profile on the Focus profiles page.
class _RoutineTile extends StatelessWidget {
  const _RoutineTile({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 4),
        leading: Icon(icon),
        title: Text(title),
        subtitle: Text(subtitle),
        trailing: const Icon(Icons.chevron_right),
        onTap: onTap,
      ),
    );
  }
}

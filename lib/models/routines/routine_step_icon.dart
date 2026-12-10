import 'package:flutter/material.dart';

import '../app_icons.dart';
import 'routine_step.dart';

/// The icon for [step]: the one the user picked, or for steps without a
/// pick, one guessed from words in the title ("shower", "journal", …).
IconData iconForStep(RoutineStep step) {
  final picked = pickableIcon(step.icon);
  if (picked != null) return picked;

  final title = step.title.toLowerCase();
  if (title.contains('water') ||
      title.contains('matcha') ||
      title.contains('chamomile')) {
    return Icons.local_drink_outlined;
  }
  if (title.contains('shower')) return Icons.shower_outlined;
  if (title.contains('breath') || title.contains('stretch')) {
    return Icons.self_improvement_outlined;
  }
  if (title.contains('journal')) return Icons.edit_note_rounded;
  if (title.contains('phone') || title.contains('screen')) {
    return Icons.phone_iphone_rounded;
  }
  if (title.contains('priority')) return Icons.checklist_rounded;
  if (title.contains('skincare')) return Icons.spa_outlined;
  return Icons.circle_outlined;
}

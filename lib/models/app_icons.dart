import 'package:flutter/material.dart';

/// The icons a user can pick for a routine step or a focus profile, by key.
///
/// Saved by key ("book"), never by code point: code points change between
/// icon font versions, and release builds remove icons that aren't written
/// in the code (icon tree shaking). Don't rename keys, because saved choices
/// use them; add new icons at the end.
const pickableIcons = <String, IconData>{
  'sun': Icons.wb_sunny_outlined,
  'twilight': Icons.wb_twilight,
  'moon': Icons.nightlight_outlined,
  'night': Icons.nights_stay_outlined,
  'bed': Icons.bed_outlined,
  'water': Icons.local_drink_outlined,
  'coffee': Icons.coffee_outlined,
  'tea': Icons.emoji_food_beverage_outlined,
  'breakfast': Icons.breakfast_dining_outlined,
  'shower': Icons.shower_outlined,
  'skincare': Icons.spa_outlined,
  'wash': Icons.clean_hands_outlined,
  'stretch': Icons.self_improvement_outlined,
  'walk': Icons.directions_walk_outlined,
  'run': Icons.directions_run_outlined,
  'workout': Icons.fitness_center_outlined,
  'journal': Icons.edit_note_outlined,
  'book': Icons.menu_book_outlined,
  'music': Icons.music_note_outlined,
  'plan': Icons.checklist_rounded,
  'work': Icons.work_outline,
  'study': Icons.school_outlined,
  'laptop': Icons.laptop_outlined,
  'clothes': Icons.checkroom_outlined,
  'clean': Icons.cleaning_services_outlined,
  'phone_off': Icons.phonelink_off_outlined,
  'pet': Icons.pets_outlined,
  'plant': Icons.local_florist_outlined,
  'mind': Icons.psychology_outlined,
  'heart': Icons.favorite_outline,
};

/// The icon for [key], or null for a missing or unknown key.
IconData? pickableIcon(String? key) => key == null ? null : pickableIcons[key];

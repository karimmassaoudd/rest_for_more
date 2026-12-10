import 'package:flutter/material.dart';

import '../../models/app_icons.dart';
import '../../models/focus/focus_profile_meta.dart';
import '../data_layer/data_manager.dart' as data_manager;

/// The icon the user picked for each focus profile, kept in the save file
/// under [saveKey] as profile id → icon key. The app_blocker plugin doesn't
/// store icons, so they live here.
///
/// Profiles without a pick show their built-in icon (focus_profile_meta).
/// [load] once at start-up; listen to [chosen] to redraw when one changes.
class FocusProfileIcons {
  FocusProfileIcons._();
  static final instance = FocusProfileIcons._();

  /// Don't rename: saved picks use it.
  static const saveKey = 'focusProfileIcons';

  /// Profile id → icon key.
  final chosen = ValueNotifier<Map<String, String>>(const {});

  Future<void> load() async {
    try {
      final saved = await data_manager.loadValue(saveKey);
      chosen.value = {
        if (saved is Map)
          for (final entry in saved.entries)
            if (entry.key is String && entry.value is String)
              entry.key as String: entry.value as String,
      };
    } catch (error) {
      debugPrint('Loading focus profile icons failed: $error');
    }
  }

  /// The icon to show for [profileId]. Built-in profiles always show their
  /// own icon; any icon picked for them earlier is ignored.
  IconData iconFor(String profileId) {
    final meta = metaFor(profileId);
    if (meta.isCore) return meta.icon;
    return pickableIcon(chosen.value[profileId]) ?? meta.icon;
  }

  /// The picked icon key, or null when the built-in icon is used.
  String? keyFor(String profileId) => chosen.value[profileId];

  Future<void> setIcon(String profileId, String iconKey) async {
    await data_manager.updateValue(
      saveKey,
      (saved) => <Object?, Object?>{
        if (saved is Map) ...saved,
        profileId: iconKey,
      },
    );
    chosen.value = {...chosen.value, profileId: iconKey};
  }

  /// Forgets the icon of a deleted profile.
  Future<void> remove(String profileId) async {
    if (!chosen.value.containsKey(profileId)) return;
    await data_manager.updateValue(
      saveKey,
      (saved) =>
          <Object?, Object?>{if (saved is Map) ...saved}..remove(profileId),
    );
    chosen.value = {...chosen.value}..remove(profileId);
  }

  @visibleForTesting
  void resetForTest() => chosen.value = const {};
}

import 'package:app_blocker/app_blocker.dart';
import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/focus/focus_profile_icons.dart';
import '../../theme/app_fonts.dart';
import '../../theme/app_palette.dart';

/// One tappable row in the Home profile list:
/// profile icon, name, number of blocked apps and a chevron.
class FocusProfileTile extends StatelessWidget {
  const FocusProfileTile({
    super.key,
    required this.profile,
    required this.onTap,
  });

  final BlockProfile profile;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: Material(
        color: context.palette.surface,
        borderRadius: BorderRadius.circular(16),
        child: InkWell(
          borderRadius: BorderRadius.circular(16),
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                ValueListenableBuilder<Map<String, String>>(
                  valueListenable: FocusProfileIcons.instance.chosen,
                  builder: (context, _, _) => Icon(
                    FocusProfileIcons.instance.iconFor(profile.id),
                    size: 32,
                    color: context.palette.accent,
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        profile.name,
                        style: AppFonts.manrope(
                          size: 18,
                          weight: FontWeight.w600,
                        ),
                      ),
                      Text(
                        AppLocalizations.of(context)
                            .focusAppsBlocked(profile.appIdentifiers.length),
                        style: AppFonts.manrope(
                          size: 13,
                          color: context.palette.muted,
                        ),
                      ),
                    ],
                  ),
                ),
                Icon(Icons.chevron_right, color: context.palette.accent),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

import 'package:app_blocker/app_blocker.dart';
import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../services/focus/focus_profile_icons.dart';
import '../../services/focus/profile_events.dart';
import '../../theme/app_fonts.dart';
import '../../theme/app_palette.dart';
import '../../widgets/common/rfm_app_bar.dart';
import '../../widgets/focus/profile_dialog.dart';

/// All focus profiles, opened from Settings → Edit profiles.
///
/// Tap a profile to open its detail page; "Create Profile" adds a new,
/// empty profile with the name the user types.
class FocusProfilesScreen extends StatefulWidget {
  const FocusProfilesScreen({super.key});

  @override
  State<FocusProfilesScreen> createState() => _FocusProfilesScreenState();
}

class _FocusProfilesScreenState extends State<FocusProfilesScreen> {
  final _blocker = AppBlocker.instance;
  List<BlockProfile> _profiles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _loadProfiles();
  }

  Future<void> _loadProfiles() async {
    try {
      final fetched = await _blocker.getProfiles();
      if (!mounted) return;
      setState(() {
        _profiles = fetched;
        _loading = false;
      });
    } catch (error) {
      debugPrint('Loading profiles failed: $error');
      if (!mounted) return;
      setState(() => _loading = false);
    }
  }

  /// Asks for a name and an icon, and creates an empty profile with them.
  Future<void> _onCreatePressed() async {
    final details = await showProfileDialog(
      context,
      title: 'New profile',
      confirmLabel: 'Create',
    );
    if (details == null) return;

    // The creation time is unique enough as an id.
    final id = DateTime.now().millisecondsSinceEpoch.toString();
    try {
      await _blocker.createProfile(
        BlockProfile(id: id, name: details.name, appIdentifiers: []),
      );
      final icon = details.icon;
      if (icon != null) await FocusProfileIcons.instance.setIcon(id, icon);
      profilesChanged.value++;
      await _loadProfiles();
    } catch (error) {
      debugPrint('Creating profile failed: $error');
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text("Couldn't create the profile. Try again."),
        ),
      );
    }
  }

  /// Opens the detail page and reloads afterwards (it may have been renamed or deleted).
  Future<void> _openProfile(BlockProfile profile) async {
    await context.push('/settings/focus-profiles/detail', extra: profile);
    await _loadProfiles();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: rfmScaffoldAppBar(title: 'Focus profiles'),
      body: Column(
        children: [
          Expanded(child: _buildList()),
          SafeArea(
            top: false,
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _onCreatePressed,
                  child: const Text('Create profile'),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildList() {
    if (_loading) return const Center(child: CircularProgressIndicator());

    if (_profiles.isEmpty) {
      return Center(
        child: Text(
          'No profiles yet.\nTap "Create profile" to add one.',
          textAlign: TextAlign.center,
          style: AppFonts.manrope(size: 14, color: context.palette.muted),
        ),
      );
    }

    return ListView.builder(
      itemCount: _profiles.length,
      itemBuilder: (context, index) {
        final profile = _profiles[index];
        return Card(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          child: ListTile(
            contentPadding: const EdgeInsets.symmetric(
              horizontal: 16,
              vertical: 4,
            ),
            leading: ValueListenableBuilder<Map<String, String>>(
              valueListenable: FocusProfileIcons.instance.chosen,
              builder: (context, _, _) =>
                  Icon(FocusProfileIcons.instance.iconFor(profile.id)),
            ),
            title: Text(profile.name),
            subtitle: Text(
              AppLocalizations.of(context)
                  .focusAppsBlocked(profile.appIdentifiers.length),
            ),
            onTap: () => _openProfile(profile),
          ),
        );
      },
    );
  }
}

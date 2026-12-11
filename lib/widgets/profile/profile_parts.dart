import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../l10n/app_localizations.dart';
import '../../services/backup/backup_payload.dart';
import '../../services/backup/backup_service.dart';
import '../../theme/app_fonts.dart';
import '../../theme/app_palette.dart';
import '../backup/backup_messages.dart';
import '../common/confirm_dialog.dart';

/// Profile page frame: centred title above a scrollable list.
/// Same layout for signed-in and guest.
class ProfileLayout extends StatelessWidget {
  const ProfileLayout({super.key, required this.children});

  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return ListView(
      padding: EdgeInsets.fromLTRB(
        24,
        16,
        24,
        32 + MediaQuery.paddingOf(context).bottom,
      ),
      children: [
        Center(
          child: Text(
            l10n.profileTitle,
            style: AppFonts.cormorant(
              size: 32,
              weight: FontWeight.w600,
              color: context.palette.text,
            ),
          ),
        ),
        const SizedBox(height: 24),
        ...children,
      ],
    );
  }
}

/// Small uppercase heading above a section, with an optional
/// "Coming soon" chip.
class ProfileSectionLabel extends StatelessWidget {
  const ProfileSectionLabel(this.text, {super.key, this.comingSoon = false});

  final String text;
  final bool comingSoon;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 24, 4, 8),
      child: Row(
        children: [
          Text(
            text.toUpperCase(),
            style: AppFonts.manrope(
              size: 11,
              weight: FontWeight.w700,
              color: context.palette.muted,
            ).copyWith(letterSpacing: 1.5),
          ),
          if (comingSoon) ...[const SizedBox(width: 8), const ComingSoonChip()],
        ],
      ),
    );
  }
}

/// Rounded surface-coloured panel that groups rows.
class ProfilePanel extends StatelessWidget {
  const ProfilePanel({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: context.palette.surface,
      borderRadius: BorderRadius.circular(16),
      clipBehavior: Clip.antiAlias,
      child: child,
    );
  }
}

/// Round avatar showing the user's initials.
class ProfileAvatar extends StatelessWidget {
  const ProfileAvatar({super.key, required this.initials});

  final String initials;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ExcludeSemantics(
      child: Container(
        width: 52,
        height: 52,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: palette.accent,
        ),
        child: Text(
          initials,
          style: AppFonts.manrope(
            size: 17,
            weight: FontWeight.w700,
            color: palette.onAccent,
          ),
        ),
      ),
    );
  }
}

/// Tappable row with an icon and label (log out, delete account).
/// Disabled while [onTap] is null. [color] defaults to the text colour.
class ProfileActionRow extends StatelessWidget {
  const ProfileActionRow({
    super.key,
    required this.label,
    required this.icon,
    required this.onTap,
    this.color,
  });

  final String label;
  final IconData icon;
  final VoidCallback? onTap;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final rowColor = color ?? context.palette.text;
    return ListTile(
      onTap: onTap,
      enabled: onTap != null,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(icon, color: rowColor, size: 22),
      title: Text(
        label,
        style: AppFonts.manrope(
          size: 15,
          weight: FontWeight.w600,
          color: rowColor,
        ),
      ),
    );
  }
}

/// "Back up my data" row: uploads everything now and shows when the last
/// backup was made. Only on the logged-in profile.
class BackupRow extends StatefulWidget {
  const BackupRow({super.key});

  @override
  State<BackupRow> createState() => _BackupRowState();
}

class _BackupRowState extends State<BackupRow> {
  bool _busy = false;

  Future<void> _backUp() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);
    String message;
    try {
      await BackupService.instance.backUpNow();
      message = l10n.profileBackupDone;
    } on BackupException catch (error) {
      message = backupProblemText(l10n, error.problem);
    }
    if (mounted) setState(() => _busy = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return ValueListenableBuilder<DateTime?>(
      valueListenable: BackupService.instance.lastBackup,
      builder: (context, last, _) => ListTile(
        onTap: _busy ? null : _backUp,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16),
        leading: Icon(
          Icons.cloud_upload_outlined,
          color: palette.muted,
          size: 22,
        ),
        title: Text(
          l10n.profileBackup,
          style: AppFonts.manrope(
            size: 15,
            weight: FontWeight.w600,
            color: palette.text,
          ),
        ),
        subtitle: Text(
          last == null
              ? l10n.profileLastBackup
              : l10n.profileLastBackupAt(formatBackupTime(context, last)),
          style: AppFonts.manrope(size: 12, color: palette.muted),
        ),
        trailing: _busy
            ? const SizedBox(
                width: 22,
                height: 22,
                child: CircularProgressIndicator(strokeWidth: 2),
              )
            : Icon(Icons.chevron_right, color: palette.muted),
      ),
    );
  }
}

/// "Load my backup" row: downloads the backup, asks first, then replaces
/// the data on this phone with it.
class LoadBackupRow extends StatefulWidget {
  const LoadBackupRow({super.key});

  @override
  State<LoadBackupRow> createState() => _LoadBackupRowState();
}

class _LoadBackupRowState extends State<LoadBackupRow> {
  bool _busy = false;

  Future<void> _load() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    setState(() => _busy = true);

    BackupPayload? backup;
    var message = l10n.restoreNoBackup;
    try {
      backup = await BackupService.instance.download();
    } on BackupException catch (error) {
      message = backupProblemText(l10n, error.problem);
    }
    if (!mounted) return;
    setState(() => _busy = false);
    if (backup == null) {
      messenger
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(message)));
      return;
    }

    final time = BackupService.instance.lastBackup.value;
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.restoreConfirmTitle,
      message: l10n.restoreConfirmMessage(
        time == null ? '' : formatBackupTime(context, time),
      ),
      confirmLabel: l10n.restoreLoad,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);
    await applyBackup(context, backup);
    if (mounted) setState(() => _busy = false);
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return ListTile(
      onTap: _busy ? null : _load,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(
        Icons.cloud_download_outlined,
        color: palette.muted,
        size: 22,
      ),
      title: Text(
        l10n.restoreRow,
        style: AppFonts.manrope(
          size: 15,
          weight: FontWeight.w600,
          color: palette.text,
        ),
      ),
      subtitle: Text(
        l10n.restoreRowSubtitle,
        style: AppFonts.manrope(size: 12, color: palette.muted),
      ),
      trailing: _busy
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : Icon(Icons.chevron_right, color: palette.muted),
    );
  }
}

/// "Clear data on this phone" row (REST-188): deletes everything on this
/// phone after a confirm. The account and the online backup stay.
class ClearDataRow extends StatefulWidget {
  const ClearDataRow({super.key});

  @override
  State<ClearDataRow> createState() => _ClearDataRowState();
}

class _ClearDataRowState extends State<ClearDataRow> {
  bool _busy = false;

  Future<void> _clear() async {
    final l10n = AppLocalizations.of(context);
    final messenger = ScaffoldMessenger.of(context);
    final router = GoRouter.of(context);
    final confirmed = await showConfirmDialog(
      context,
      title: l10n.profileClearDataTitle,
      message: l10n.profileClearDataMessage,
      confirmLabel: l10n.profileClearDataConfirm,
      destructive: true,
    );
    if (!confirmed || !mounted) return;
    setState(() => _busy = true);

    var message = l10n.profileClearDataDone;
    var cleared = true;
    try {
      await BackupService.instance.clearThisPhone();
    } on BackupException catch (error) {
      cleared = false;
      message = error.problem == BackupProblem.sessionRunning
          ? l10n.backupSessionRunning
          : l10n.profileClearDataFailed;
    }
    if (mounted) setState(() => _busy = false);
    messenger
      ..hideCurrentSnackBar()
      ..showSnackBar(SnackBar(content: Text(message)));
    if (cleared) router.go('/');
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final palette = context.palette;
    return ListTile(
      onTap: _busy ? null : _clear,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(
        Icons.delete_sweep_outlined,
        color: palette.error,
        size: 22,
      ),
      title: Text(
        l10n.profileClearData,
        style: AppFonts.manrope(
          size: 15,
          weight: FontWeight.w600,
          color: palette.error,
        ),
      ),
      subtitle: Text(
        l10n.profileClearDataSubtitle,
        style: AppFonts.manrope(size: 12, color: palette.muted),
      ),
      trailing: _busy
          ? const SizedBox(
              width: 22,
              height: 22,
              child: CircularProgressIndicator(strokeWidth: 2),
            )
          : null,
    );
  }
}

/// "How Rest For More works" row: reopens the onboarding tutorial as a
/// manual. Done or back returns here; nothing else changes.
class ManualRow extends StatelessWidget {
  const ManualRow({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ListTile(
      onTap: () => context.push('/manual'),
      contentPadding: const EdgeInsets.symmetric(horizontal: 16),
      leading: Icon(Icons.menu_book_outlined, color: palette.muted, size: 22),
      title: Text(
        AppLocalizations.of(context).profileManual,
        style: AppFonts.manrope(
          size: 15,
          weight: FontWeight.w600,
          color: palette.text,
        ),
      ),
      trailing: Icon(Icons.chevron_right, color: palette.muted),
    );
  }
}

/// Small yellow "Coming soon" tag.
class ComingSoonChip extends StatelessWidget {
  const ComingSoonChip({super.key});

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: palette.highlight.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        AppLocalizations.of(context).profileComingSoon,
        style: AppFonts.manrope(
          size: 11,
          weight: FontWeight.w700,
          color: palette.text,
        ),
      ),
    );
  }
}

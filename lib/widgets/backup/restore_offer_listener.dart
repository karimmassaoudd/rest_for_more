import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../services/backup/backup_service.dart';
import '../common/confirm_dialog.dart';
import 'backup_messages.dart';

/// Asks "Welcome back … Load it on this phone?" when BackupService has a
/// backup to offer after logging in. Wraps the tab pages in AppNavShell.
class RestoreOfferListener extends StatefulWidget {
  const RestoreOfferListener({super.key, required this.child});

  final Widget child;

  @override
  State<RestoreOfferListener> createState() => _RestoreOfferListenerState();
}

class _RestoreOfferListenerState extends State<RestoreOfferListener> {
  final _service = BackupService.instance;
  bool _asking = false;

  @override
  void initState() {
    super.initState();
    _service.restoreOffer.addListener(_onOffer);
    // The offer may have come before the tabs were shown.
    WidgetsBinding.instance.addPostFrameCallback((_) => _onOffer());
  }

  @override
  void dispose() {
    _service.restoreOffer.removeListener(_onOffer);
    super.dispose();
  }

  Future<void> _onOffer() async {
    final offer = _service.restoreOffer.value;
    if (offer == null || _asking || !mounted) return;
    _asking = true;
    final l10n = AppLocalizations.of(context);
    final load = await showConfirmDialog(
      context,
      title: l10n.restoreOfferTitle,
      message: l10n.restoreOfferMessage(formatBackupTime(context, offer.time)),
      confirmLabel: l10n.restoreLoad,
      cancelLabel: l10n.restoreNotNow,
    );
    _asking = false;
    if (!mounted) return;
    if (load) {
      _service.restoreOffer.value = null;
      await applyBackup(context, offer.backup);
    } else {
      await _service.dismissRestoreOffer();
    }
  }

  @override
  Widget build(BuildContext context) => widget.child;
}

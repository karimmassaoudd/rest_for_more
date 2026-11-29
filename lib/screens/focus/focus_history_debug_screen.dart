import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../models/focus/focus_session_record.dart';
import '../../services/focus/focus_session_history.dart';
import '../../theme/app_palette.dart';
import '../../widgets/common/rfm_app_bar.dart';

/// Developer page (debug builds only): every saved focus session as plain
/// text, newest first, plus a button that copies the raw JSON.
///
/// Opened by long-pressing the header on the timer screen. Not the
/// Progress tab: just a way to check what's being saved.
class FocusHistoryDebugScreen extends StatefulWidget {
  const FocusHistoryDebugScreen({
    super.key,
    this.history = const FocusSessionHistory(),
  });

  final FocusSessionHistory history;

  @override
  State<FocusHistoryDebugScreen> createState() =>
      _FocusHistoryDebugScreenState();
}

class _FocusHistoryDebugScreenState extends State<FocusHistoryDebugScreen> {
  late final Future<List<FocusSessionRecord>> _sessions = widget.history
      .loadAll();

  Future<void> _copyJson(List<FocusSessionRecord> sessions) async {
    final json = const JsonEncoder.withIndent('  ')
        .convert([for (final session in sessions) session.toJson()]);
    await Clipboard.setData(ClipboardData(text: json));
    if (!mounted) return;
    ScaffoldMessenger.of(context)
        .showSnackBar(const SnackBar(content: Text('Sessions copied as JSON')));
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Scaffold(
      backgroundColor: palette.background,
      appBar: rfmScaffoldAppBar(title: 'Focus sessions (debug)'),
      body: FutureBuilder<List<FocusSessionRecord>>(
        future: _sessions,
        builder: (context, snapshot) {
          if (!snapshot.hasData) {
            return const Center(child: CircularProgressIndicator());
          }
          final sessions = snapshot.data!.reversed.toList(); // newest first
          if (sessions.isEmpty) {
            return Center(
              child: Text(
                'No sessions yet.',
                style: TextStyle(color: palette.muted),
              ),
            );
          }
          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              Align(
                alignment: Alignment.centerRight,
                child: TextButton.icon(
                  onPressed: () => _copyJson(sessions),
                  icon: Icon(Icons.copy_rounded, color: palette.accent),
                  label: Text(
                    'Copy JSON',
                    style: TextStyle(color: palette.accent),
                  ),
                ),
              ),
              for (final session in sessions)
                Padding(
                  padding: const EdgeInsets.only(bottom: 20),
                  child: SelectableText(
                    _sessionText(session),
                    style: TextStyle(
                      fontFamily: 'monospace',
                      fontSize: 12.5,
                      height: 1.45,
                      color: palette.text,
                    ),
                  ),
                ),
            ],
          );
        },
      ),
    );
  }

  String _sessionText(FocusSessionRecord s) => [
    '${_date(s.startedAt)}  ${_time(s.startedAt)} → ${_time(s.endedAt)}'
        '  (UTC${s.utcOffsetMinutes >= 0 ? '+' : ''}${s.utcOffsetMinutes ~/ 60})',
    '${s.profileName}  ${s.endReason.name}${s.completed ? ' ✓' : ''}',
    'planned ${_duration(s.plannedMillis)}  focus ${_duration(s.focusMillis)}',
    'breaks ${s.breaksTaken}/${s.breaksAllowed}  (${_duration(s.breakMillis)})',
    'blocked ${s.blockedAppCount}: ${s.blockedApps.join(', ')}',
    'available ${s.alwaysAvailableApps.length}: '
        '${s.alwaysAvailableApps.join(', ')}',
    'emergency unlocks ${s.emergencyUnlocks}'
        ' (cancelled ${s.emergencyUnlockCancels})',
    'attempts ${s.blockedAttemptsTotal}: '
        '${s.blockedAttempts.entries.map((e) => '${e.key} ×${e.value}').join(', ')}',
  ].join('\n');

  String _two(int n) => n.toString().padLeft(2, '0');

  String _date(DateTime t) => '${t.year}-${_two(t.month)}-${_two(t.day)}';

  String _time(DateTime t) => '${_two(t.hour)}:${_two(t.minute)}';

  /// "25:00" (minutes:seconds).
  String _duration(int millis) {
    final seconds = millis ~/ 1000;
    return '${_two(seconds ~/ 60)}:${_two(seconds % 60)}';
  }
}

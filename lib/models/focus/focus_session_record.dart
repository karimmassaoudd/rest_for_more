/// How a focus session ended.
enum SessionEndReason {
  /// The timer reached zero.
  timeUp,

  /// The user tapped Stop before the time was up.
  stopped,

  /// An emergency unlock on the block screen ended it.
  emergencyUnlock,
}

/// One finished focus session in the session history.
///
/// Only raw facts are saved; the Progress page works out totals and
/// averages. Saved as JSON. Fields added later are optional, so older
/// entries still load (missing values become 0 / empty).
class FocusSessionRecord {
  const FocusSessionRecord({
    required this.startedAt,
    required this.endedAt,
    required this.utcOffsetMinutes,
    required this.profileId,
    required this.profileName,
    required this.plannedMillis,
    required this.breakMillis,
    required this.breaksTaken,
    required this.breaksAllowed,
    required this.blockedApps,
    required this.endReason,
    this.emergencyUnlocks = 0,
    this.emergencyUnlockCancels = 0,
    this.alwaysAvailableApps = const [],
    this.blockedAttempts = const {},
  });

  /// Format version of the saved JSON. Raise it if a field changes meaning.
  static const version = 1;

  final DateTime startedAt;
  final DateTime endedAt;

  /// The phone's time zone at the start (e.g. 60 for UTC+1), so the
  /// session counts for the right day even after travel or a clock change.
  final int utcOffsetMinutes;

  final String profileId;

  /// Kept as it was, even if the profile is renamed or deleted later.
  final String profileName;

  /// The length the user chose.
  final int plannedMillis;

  /// Time spent on breaks (only the part that actually passed).
  final int breakMillis;

  final int breaksTaken;
  final int breaksAllowed;

  /// App ids that were actually blocked (without always-available apps).
  final List<String> blockedApps;

  /// App ids that stayed usable during the session: the user's own
  /// always-available apps plus the phone and messages apps.
  final List<String> alwaysAvailableApps;

  final SessionEndReason endReason;

  /// How often an emergency unlock was used during the session.
  final int emergencyUnlocks;

  /// How often the user opened Emergency unlock but chose Stay focused.
  final int emergencyUnlockCancels;

  /// Attempts to open a blocked app during the session, per app id
  /// ("you resisted Instagram 4 times"). Empty until this is recorded.
  final Map<String, int> blockedAttempts;

  /// Unique id: the start time in milliseconds.
  String get id => '${startedAt.millisecondsSinceEpoch}';

  bool get completed => endReason == SessionEndReason.timeUp;

  int get blockedAppCount => blockedApps.length;

  /// Time actually spent focusing: from start to end, minus breaks.
  int get focusMillis {
    final millis = endedAt.difference(startedAt).inMilliseconds - breakMillis;
    return millis < 0 ? 0 : millis;
  }

  int get blockedAttemptsTotal =>
      blockedAttempts.values.fold(0, (sum, count) => sum + count);

  /// The calendar day the session started, in the time zone it started in.
  DateTime get startDay {
    final local = startedAt.toUtc().add(Duration(minutes: utcOffsetMinutes));
    return DateTime(local.year, local.month, local.day);
  }

  Map<String, dynamic> toJson() => {
    'v': version,
    'startedAt': startedAt.millisecondsSinceEpoch,
    'endedAt': endedAt.millisecondsSinceEpoch,
    'utcOffsetMinutes': utcOffsetMinutes,
    'profileId': profileId,
    'profileName': profileName,
    'plannedMillis': plannedMillis,
    'breakMillis': breakMillis,
    'breaksTaken': breaksTaken,
    'breaksAllowed': breaksAllowed,
    'blockedApps': blockedApps,
    'alwaysAvailableApps': alwaysAvailableApps,
    'endReason': endReason.name,
    'emergencyUnlocks': emergencyUnlocks,
    'emergencyUnlockCancels': emergencyUnlockCancels,
    'blockedAttempts': blockedAttempts,
  };

  factory FocusSessionRecord.fromJson(Map<String, dynamic> json) {
    return FocusSessionRecord(
      startedAt: DateTime.fromMillisecondsSinceEpoch(json['startedAt'] as int),
      endedAt: DateTime.fromMillisecondsSinceEpoch(json['endedAt'] as int),
      utcOffsetMinutes: json['utcOffsetMinutes'] as int? ?? 0,
      profileId: json['profileId'] as String? ?? '',
      profileName: json['profileName'] as String? ?? '',
      plannedMillis: json['plannedMillis'] as int? ?? 0,
      breakMillis: json['breakMillis'] as int? ?? 0,
      breaksTaken: json['breaksTaken'] as int? ?? 0,
      breaksAllowed: json['breaksAllowed'] as int? ?? 0,
      blockedApps: (json['blockedApps'] as List?)?.cast<String>() ?? const [],
      alwaysAvailableApps:
          (json['alwaysAvailableApps'] as List?)?.cast<String>() ?? const [],
      endReason:
          SessionEndReason.values.asNameMap()[json['endReason']] ??
          SessionEndReason.stopped,
      emergencyUnlocks: json['emergencyUnlocks'] as int? ?? 0,
      emergencyUnlockCancels: json['emergencyUnlockCancels'] as int? ?? 0,
      blockedAttempts:
          (json['blockedAttempts'] as Map?)?.map(
            (app, count) => MapEntry(app as String, count as int),
          ) ??
          const {},
    );
  }
}

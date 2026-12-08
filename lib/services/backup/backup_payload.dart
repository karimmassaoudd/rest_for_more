import 'package:app_blocker/app_blocker.dart';

/// Goes up when the backup's layout changes. An older app refuses a backup
/// with a higher number instead of restoring half of it.
const backupFormatVersion = 1;

/// Everything a backup holds.
class BackupPayload {
  const BackupPayload({
    required this.saveFile,
    required this.profiles,
    required this.alwaysAvailableApps,
  });

  /// The whole LocalSaveFile.json (routines, history, icons, ...).
  final Map<String, dynamic> saveFile;

  /// Focus profiles; only id, name and blocked apps are kept.
  final List<BlockProfile> profiles;

  /// Profile id → package names.
  final Map<String, List<String>> alwaysAvailableApps;

  Map<String, dynamic> toJson() => {
    'version': backupFormatVersion,
    'saveFile': saveFile,
    'profiles': [
      for (final profile in profiles)
        {
          'id': profile.id,
          'name': profile.name,
          'appIdentifiers': profile.appIdentifiers,
        },
    ],
    'alwaysAvailableApps': alwaysAvailableApps,
  };

  /// Reads a backup. Throws [FormatException] when it isn't one or a newer
  /// app version made it. Broken profile entries are skipped.
  factory BackupPayload.fromJson(Object? json) {
    if (json is! Map) throw const FormatException('Not a backup');
    final version = json['version'];
    if (version is! int || version > backupFormatVersion) {
      throw FormatException('Backup format $version is not supported');
    }
    final saveFile = json['saveFile'];
    final profiles = json['profiles'];
    final apps = json['alwaysAvailableApps'];
    if (saveFile is! Map || profiles is! List || apps is! Map) {
      throw const FormatException('Backup is incomplete');
    }
    return BackupPayload(
      saveFile: Map<String, dynamic>.from(saveFile),
      profiles: [
        for (final profile in profiles)
          if (profile is Map &&
              profile['id'] is String &&
              profile['name'] is String)
            BlockProfile(
              id: profile['id'] as String,
              name: profile['name'] as String,
              appIdentifiers: _strings(profile['appIdentifiers']),
            ),
      ],
      alwaysAvailableApps: {
        for (final entry in apps.entries)
          if (entry.key is String) entry.key as String: _strings(entry.value),
      },
    );
  }

  static List<String> _strings(Object? list) => [
    if (list is List)
      for (final item in list)
        if (item is String) item,
  ];
}

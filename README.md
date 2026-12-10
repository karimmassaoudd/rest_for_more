# Rest For More

Flutter app (Android first) that helps you put your phone away: focus
sessions that block distracting apps, morning and evening routines, and a
Progress page.

## Run it

1. Install Flutter (Dart SDK 3.13+) and run `flutter pub get`.
2. Copy `env.example.json` to `env.json` in the project root and fill in the values. **Never commit `env.json`.**
   Ask the team for the values. Without the two Supabase keys the app
   still works; only backup is off.
3. `flutter run --dart-define-from-file=env.json`
   (or the "Rest For More" launch configuration in VS Code).

## Before a pull request

`flutter analyze` and `flutter test` must both pass.

## Where data lives

- **On the phone:** `LocalSaveFile.json` (routines, history, icons) via
  `lib/services/data_layer/data_manager.dart`; focus profiles in the
  app_blocker plugin.
- **Login:** Clerk.
- **Backup:** Supabase, one row per user. Setup: `supabase/setup.sql` and
  `supabase/functions/delete-account/`.

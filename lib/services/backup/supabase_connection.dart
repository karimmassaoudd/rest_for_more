import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_service.dart';

/// Read from clerk.json: flutter run --dart-define-from-file=clerk.json
const supabaseUrl = String.fromEnvironment('SUPABASE_URL');

/// The publishable (anon) key. Never the secret / service_role key.
const supabaseAnonKey = String.fromEnvironment('SUPABASE_ANON_KEY');

/// The connection to Supabase, where backups are stored.
///
/// Login stays with Clerk: every request to Supabase carries the user's
/// Clerk session token, and the rules on the `backups` table only allow
/// the user's own row. Guests have no token and can't reach anything.
///
/// Started in the background in main(); without keys or internet the app
/// works as before, only backup is unavailable.
class SupabaseConnection {
  SupabaseConnection._();
  static final instance = SupabaseConnection._();

  bool _ready = false;

  /// For noticing the moment someone logs in.
  bool _wasSignedIn = false;

  /// Both keys are in clerk.json.
  bool get isConfigured => supabaseUrl.isNotEmpty && supabaseAnonKey.isNotEmpty;

  /// Supabase has started and can be used.
  bool get isReady => _ready;

  SupabaseClient get client => Supabase.instance.client;

  Future<void> start() async {
    if (_ready) return;
    if (!isConfigured) {
      debugPrint('Supabase keys missing in clerk.json: backup is off.');
      return;
    }
    try {
      await Supabase.initialize(
        url: supabaseUrl,
        publishableKey: supabaseAnonKey,
        accessToken: _clerkToken,
      );
      _ready = true;
      unawaited(_watchLogin());
    } catch (error) {
      debugPrint('Supabase could not start: $error');
    }
  }

  /// Reacts when someone logs in (also when the app starts already logged
  /// in). For now only the debug check; later the backup and the restore
  /// offer start here.
  Future<void> _watchLogin() async {
    try {
      final auth = await AuthService.instance.state;
      void onAuthChanged() {
        final signedIn = auth.isSignedIn;
        if (signedIn && !_wasSignedIn && kDebugMode) {
          unawaited(_debugCheck());
        }
        _wasSignedIn = signedIn;
      }

      auth.addListener(onAuthChanged);
      onAuthChanged();
    } catch (error) {
      debugPrint('Supabase could not watch the login: $error');
    }
  }

  /// The logged-in user's Clerk session token, or null for guests.
  static Future<String?> _clerkToken() async {
    try {
      final auth = await AuthService.instance.state.timeout(
        const Duration(seconds: 15),
      );
      if (!auth.isSignedIn) return null;
      final token = await auth.sessionToken();
      return token.jwt;
    } catch (error) {
      debugPrint('No Clerk token for Supabase: $error');
      return null;
    }
  }

  /// Debug builds only: says in the console whether the backups table can
  /// be reached. Remove once backup works.
  Future<void> _debugCheck() async {
    if (await _clerkToken() == null) {
      debugPrint(
        'Supabase check skipped: not logged in (guests have no access).',
      );
      return;
    }
    try {
      final row = await client
          .from('backups')
          .select('updated_at')
          .maybeSingle();
      debugPrint(
        'Supabase connection OK: '
        '${row == null ? 'no backup yet' : 'last backup ${row['updated_at']}'}',
      );
    } catch (error) {
      debugPrint('Supabase check failed: $error');
    }
  }
}

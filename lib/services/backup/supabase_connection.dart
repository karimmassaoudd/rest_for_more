import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../auth/auth_service.dart';
import 'backup_service.dart';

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

  /// Reacts when someone logs in (also when the app starts already logged in) or out: fetches or forgets the last backup time.
  Future<void> _watchLogin() async {
    try {
      final auth = await AuthService.instance.state;
      void onAuthChanged() {
        final signedIn = auth.isSignedIn;
        if (signedIn && !_wasSignedIn) {
          unawaited(BackupService.instance.onLogin());
        } else if (!signedIn && _wasSignedIn) {
          BackupService.instance.clear();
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

  /// True when someone is logged in; false for guests.
  Future<bool> hasLogin() async => await _clerkToken() != null;

  /// The logged-in user's Clerk session token, or null for guests.
  Future<String?> sessionToken() => _clerkToken();
}

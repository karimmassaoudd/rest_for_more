import 'dart:async';

import 'package:flutter/material.dart';

import 'l10n/app_localizations.dart';
import 'router.dart';
import 'services/auth/auth_service.dart';
import 'services/backup/backup_service.dart';
import 'services/backup/supabase_connection.dart';
import 'services/focus/active_focus_profile.dart';
import 'services/focus/focus_notification_navigation.dart';
import 'services/focus/focus_profile_icons.dart';
import 'services/focus/profile_bootstrap.dart';
import 'services/focus/timer_notification_service.dart';
import 'services/onboarding/welcome_choice_store.dart';
import 'services/routines/routine_session_controller.dart';
import 'services/settings/locale_controller.dart';
import 'services/settings/theme_controller.dart';
import 'theme/app_theme.dart';

/// App entry point.
///
/// Loads the saved UI preferences before `runApp`. Platform-plugin setup is
/// deliberately deferred so a slow or unavailable native service cannot hold
/// the Android launch screen forever.
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  if (clerkPublishableKey.isEmpty) {
    throw StateError(
      'Missing CLERK_PUBLISHABLE_KEY. '
      'Run with --dart-define-from-file=clerk.json',
    );
  }

  await LocaleController.instance.initialize();
  await ThemeController.instance.initialize();
  await WelcomeChoiceStore.instance.load();

  runApp(const MyApp());
  unawaited(_initializePlatformServices());
}

/// Native services are useful but must never block the first frame.
Future<void> _initializePlatformServices() async {
  await FocusProfileIcons.instance.load();
  AuthService.instance.start();
  await SupabaseConnection.instance.start();
  await TimerNotificationService.instance.init();
  // Opening the app stops a ringing end-of-session alarm.
  await TimerNotificationService.instance.stopFocusAlarmIfOver();
  await ensureCoreProfiles();
  // Continue a running routine, or unblock if its time is over.
  await RoutineSessionController.instance.restore();
}

/// Root widget.
///
/// Rebuilds MaterialApp when the language or theme changes, opens the
/// countdown screen when the user taps the running-timer notification,
/// and stops a ringing end-of-session alarm when the app is opened.
class MyApp extends StatefulWidget {
  const MyApp({super.key});

  @override
  State<MyApp> createState() => _MyAppState();
}

class _MyAppState extends State<MyApp> {
  final _settings = Listenable.merge([
    LocaleController.instance,
    ThemeController.instance,
  ]);

  /// Coming back to the app stops a ringing alarm and runs the weekly backup if it's due.
  late final AppLifecycleListener _lifecycle;

  @override
  void initState() {
    super.initState();
    FocusNotificationNavigation.instance.start(
      openTimer: _openActiveTimer,
      openRoutine: _openActiveRoutine,
    );

    // Started by tapping the countdown notification: open what it shows.
    WidgetsBinding.instance.addPostFrameCallback(
      (_) => TimerNotificationService.instance.reportLaunchTap(),
    );

    _lifecycle = AppLifecycleListener(
      onResume: () {
        unawaited(TimerNotificationService.instance.stopFocusAlarmIfOver());
        // The weekly backup, for when the app stays open for days.
        unawaited(BackupService.instance.autoBackupIfDue());
      },
    );
  }

  @override
  void dispose() {
    FocusNotificationNavigation.instance.stop();
    _lifecycle.dispose();
    super.dispose();
  }

  Future<void> _openActiveTimer() async {
    try {
      final profile = await loadActiveFocusProfile();
      if (!mounted || profile == null) return;
      router.go('/countdown', extra: profile);
    } catch (error) {
      debugPrint('Failed to open active timer: $error');
    }
  }

  /// Tapping the routine countdown: open the routine at its running step.
  Future<void> _openActiveRoutine() async {
    final session = RoutineSessionController.instance;
    await session.restore();
    final period = session.period;
    if (!mounted || period == null) return;
    router.go('/routine?period=${period.name}&open=active');
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, child) {
        return MaterialApp.router(
          title: 'Rest For More',
          debugShowCheckedModeBanner: false,
          theme: buildAppTheme(brightness: Brightness.light),
          darkTheme: buildAppTheme(brightness: Brightness.dark),
          themeMode: ThemeController.instance.themeMode,
          locale: LocaleController.instance.locale,
          supportedLocales: AppLocalizations.supportedLocales,
          localizationsDelegates: AppLocalizations.localizationsDelegates,
          routerConfig: router,
        );
      },
    );
  }
}

import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_rest_for_more/screens/routines/routine_editor_evening.dart';
import 'package:flutter_application_rest_for_more/screens/routines/routine_editor_morning.dart';
import 'package:flutter_application_rest_for_more/services/routines/routine_steps_storage.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/theme/app_palette.dart';
import 'package:flutter_application_rest_for_more/widgets/routines/rise_time_card.dart';
import 'package:flutter_application_rest_for_more/widgets/routines/routine_step_sheet.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  testWidgets('routine step editor no longer shows an icon picker', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: const Scaffold(body: RoutineStepSheet(initialTime: '21:30')),
      ),
    );

    expect(find.text('Icoon'), findsNothing);
    expect(find.byType(IconButton), findsNothing);
  });

  testWidgets('saved step time takes precedence over initial time', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: const Scaffold(
          body: RoutineStepSheet(
            step: RoutineStep(
              title: 'Read',
              time: '9:15 PM',
              duration: '10 min',
            ),
            initialTime: '07:00',
          ),
        ),
      ),
    );

    expect(find.text('21:15'), findsOneWidget);
  });

  testWidgets('initial time is used when the saved step has no time', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: const Scaffold(
          body: RoutineStepSheet(
            step: RoutineStep(title: 'Read', time: '', duration: '10 min'),
            initialTime: '07:00',
          ),
        ),
      ),
    );

    expect(find.text('07:00'), findsOneWidget);
  });

  testWidgets('evening editor starts without sample routine steps', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: EveningPage(
          stepsStorage: _EditorTestStorage(
            period: RoutinePeriod.evening,
            scheduleTime: '22:30',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Screen Curfew & Phone Away'), findsNothing);
  });

  testWidgets('new evening step uses the saved bedtime as its initial time', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: EveningPage(
          stepsStorage: _EditorTestStorage(
            period: RoutinePeriod.evening,
            scheduleTime: '23:15',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('23:15'), findsOneWidget);

    await tester.tap(find.text('+  Activiteit toevoegen'));
    await tester.pumpAndSettle();

    expect(find.text('23:15'), findsNWidgets(2));
  });

  testWidgets('morning editor starts without sample routine steps', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: MorningPage(
          stepsStorage: _EditorTestStorage(
            period: RoutinePeriod.morning,
            scheduleTime: '07:00',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cold Water & Electrolytes'), findsNothing);
  });

  testWidgets('new morning step uses the saved rise time as its initial time', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: MorningPage(
          stepsStorage: _EditorTestStorage(
            period: RoutinePeriod.morning,
            scheduleTime: '06:45',
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('06:45'), findsOneWidget);

    await tester.tap(find.text('+  Activiteit toevoegen'));
    await tester.pumpAndSettle();

    expect(find.text('06:45'), findsNWidgets(2));
  });

  testWidgets('morning editor waits for the saved rise time before showing', (
    tester,
  ) async {
    final riseTime = Completer<String>();
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: MorningPage(
          stepsStorage: _DelayedMorningStorage(riseTime.future),
        ),
      ),
    );

    expect(find.byType(CircularProgressIndicator), findsOneWidget);
    expect(find.byType(RiseTimeCard), findsNothing);

    riseTime.complete('06:20');
    await tester.pumpAndSettle();

    expect(find.byType(RiseTimeCard), findsOneWidget);
    expect(find.text('06:20'), findsOneWidget);
  });
}

class _EditorTestStorage extends RoutineStepsStorage {
  _EditorTestStorage({required super.period, required this.scheduleTime});

  final String scheduleTime;

  @override
  Future<String> loadScheduleTime() async => scheduleTime;

  @override
  Future<List<RoutineStep>> loadRoutineSteps() async => const [];

  @override
  List<RoutineStep> getRoutineSteps() => const [];
}

class _DelayedMorningStorage extends _EditorTestStorage {
  _DelayedMorningStorage(this.riseTime)
    : super(period: RoutinePeriod.morning, scheduleTime: '07:00');

  final Future<String> riseTime;

  @override
  Future<String> loadScheduleTime() => riseTime;
}

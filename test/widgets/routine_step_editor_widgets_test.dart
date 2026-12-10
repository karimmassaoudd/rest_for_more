import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/screens/routines/routine_editor_screen.dart';
import 'package:flutter_application_rest_for_more/services/routines/routine_steps_storage.dart';
import 'package:flutter_application_rest_for_more/theme/app_palette.dart';
import 'package:flutter_application_rest_for_more/widgets/routines/routine_step_dialog.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Widget app(Widget home) => MaterialApp(
    theme: ThemeData(extensions: const [AppPalette.light]),
    home: home,
  );

  group('RoutineStepDialog', () {
    testWidgets('an icon can be picked', (tester) async {
      await tester.pumpWidget(
        app(const Scaffold(body: RoutineStepDialog(initialTime: '21:30'))),
      );

      await tester.tap(find.byKey(const Key('routine-step-icon-field')));
      await tester.pumpAndSettle();
      expect(find.text('Pick an icon'), findsOneWidget);

      await tester.tap(find.byKey(const Key('icon-book')));
      await tester.pumpAndSettle();

      expect(find.text('Pick an icon'), findsNothing);
      expect(find.byIcon(Icons.menu_book_outlined), findsOneWidget);
      expect(find.text('Tap to change'), findsOneWidget);
    });

    testWidgets('a saved step time takes precedence over the initial time', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const Scaffold(
            body: RoutineStepDialog(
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

    testWidgets('the initial time is used when the step has no time', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const Scaffold(
            body: RoutineStepDialog(
              step: RoutineStep(title: 'Read', time: '', duration: '10 min'),
              initialTime: '07:00',
            ),
          ),
        ),
      );

      expect(find.text('07:00'), findsOneWidget);
    });

    testWidgets('a morning step before the wake-up time is refused', (
      tester,
    ) async {
      await tester.pumpWidget(
        app(
          const Scaffold(
            body: RoutineStepDialog(
              step: RoutineStep(
                title: 'Read',
                time: '6:00 AM',
                duration: '10 min',
              ),
              initialTime: '07:00',
              earliestTime: '07:00',
            ),
          ),
        ),
      );

      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(
        find.text('Morning steps start at or after your wake-up time (07:00).'),
        findsOneWidget,
      );
    });

    testWidgets('two steps with the same name are refused', (tester) async {
      await tester.pumpWidget(
        app(
          const Scaffold(
            body: RoutineStepDialog(
              initialTime: '07:00',
              existingTitles: {'Water'},
            ),
          ),
        ),
      );

      await tester.enterText(find.widgetWithText(TextField, 'Name'), 'water');
      await tester.tap(find.text('Add'));
      await tester.pump();

      expect(
        find.text('You already have a step called "water".'),
        findsOneWidget,
      );
    });
  });

  group('RoutineEditorScreen', () {
    Future<_EditorTestStorage> pumpEditor(
      WidgetTester tester,
      RoutinePeriod period,
      String scheduleTime,
    ) async {
      final storage = _EditorTestStorage(
        period: period,
        scheduleTime: scheduleTime,
      );
      await tester.pumpWidget(
        app(RoutineEditorScreen(period: period, stepsStorage: storage)),
      );
      await tester.pumpAndSettle();
      return storage;
    }

    Future<void> addStep(WidgetTester tester, String name) async {
      await tester.tap(find.byKey(const Key('routine-add-step')));
      await tester.pumpAndSettle();
      await tester.enterText(find.widgetWithText(TextField, 'Name'), name);
      await tester.tap(find.text('Add'));
      await tester.pumpAndSettle();
    }

    testWidgets('a new evening starts empty', (tester) async {
      await pumpEditor(tester, RoutinePeriod.evening, '22:30');

      expect(
        find.text('No steps yet. Add your first step below.'),
        findsOneWidget,
      );
    });

    testWidgets('a new evening step starts at the bedtime', (tester) async {
      await pumpEditor(tester, RoutinePeriod.evening, '23:15');
      expect(find.text('23:15'), findsOneWidget);

      await tester.tap(find.byKey(const Key('routine-add-step')));
      await tester.pumpAndSettle();

      expect(find.text('23:15'), findsNWidgets(2));
    });

    testWidgets('a new morning step starts at the wake-up time', (
      tester,
    ) async {
      await pumpEditor(tester, RoutinePeriod.morning, '06:45');
      expect(find.text('06:45'), findsOneWidget);

      await tester.tap(find.byKey(const Key('routine-add-step')));
      await tester.pumpAndSettle();

      expect(find.text('06:45'), findsNWidgets(2));
    });

    testWidgets('waits for the saved wake-up time before showing', (
      tester,
    ) async {
      final riseTime = Completer<String>();
      await tester.pumpWidget(
        app(
          RoutineEditorScreen(
            period: RoutinePeriod.morning,
            stepsStorage: _DelayedMorningStorage(riseTime.future),
          ),
        ),
      );

      expect(find.byType(CircularProgressIndicator), findsOneWidget);
      expect(find.text('Wake-up time'), findsNothing);

      riseTime.complete('06:20');
      await tester.pumpAndSettle();

      expect(find.text('Wake-up time'), findsOneWidget);
      expect(find.text('06:20'), findsOneWidget);
    });

    testWidgets('a new step is only saved after tapping Save', (tester) async {
      final storage = await pumpEditor(tester, RoutinePeriod.morning, '06:45');

      await addStep(tester, 'Water');
      expect(find.text('Water'), findsOneWidget);
      expect(storage.saved, isEmpty);

      await tester.tap(find.byKey(const Key('routine-editor-save')));
      await tester.pumpAndSettle();

      expect(storage.saved.single.single.title, 'Water');
      expect(storage.savedTime, '06:45');
      expect(find.text('Morning routine saved'), findsOneWidget);
    });

    testWidgets('leaving with unsaved changes asks first', (tester) async {
      final storage = await pumpEditor(tester, RoutinePeriod.morning, '06:45');
      await addStep(tester, 'Water');

      await tester.tap(find.byKey(const Key('rfm-app-bar-back')));
      await tester.pumpAndSettle();

      expect(find.text('Discard changes?'), findsOneWidget);
      expect(storage.saved, isEmpty);
    });
  });
}

class _EditorTestStorage extends RoutineStepsStorage {
  _EditorTestStorage({required super.period, required this.scheduleTime});

  final String scheduleTime;

  /// Every list of steps the editor saved, in order.
  final saved = <List<RoutineStep>>[];
  String? savedTime;

  @override
  Future<String> loadScheduleTime() async => scheduleTime;

  @override
  Future<List<RoutineStep>> loadRoutineSteps() async => const [];

  @override
  List<RoutineStep> getRoutineSteps() => const [];

  @override
  Future<void> saveRoutineSteps(Iterable<RoutineStep> steps) async {
    saved.add(steps.toList());
  }

  @override
  Future<void> saveScheduleTime(String time) async {
    savedTime = time;
  }
}

class _DelayedMorningStorage extends _EditorTestStorage {
  _DelayedMorningStorage(this.riseTime)
    : super(period: RoutinePeriod.morning, scheduleTime: '07:00');

  final Future<String> riseTime;

  @override
  Future<String> loadScheduleTime() => riseTime;
}

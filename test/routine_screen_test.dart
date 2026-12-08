import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_rest_for_more/models/routines/routine_step.dart';
import 'package:flutter_application_rest_for_more/screens/routines/routine_screen.dart';
import 'package:flutter_application_rest_for_more/services/routines/routine_progress_storage.dart';
import 'package:flutter_application_rest_for_more/services/routines/routine_session_controller.dart';
import 'package:flutter_application_rest_for_more/services/routines/routine_steps_storage.dart';
import 'package:flutter_application_rest_for_more/theme/app_theme.dart';
import 'package:flutter_application_rest_for_more/widgets/routines/completion_banner.dart';
import 'package:flutter_application_rest_for_more/widgets/routines/routine_item_card.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  const morningSteps = [
    RoutineStep(title: 'Drink water', time: '7:00 AM', duration: '5 min'),
    RoutineStep(title: 'Stretch', time: '7:05 AM', duration: '10 min'),
    RoutineStep(title: 'Shower', time: '7:15 AM', duration: '15 min'),
    RoutineStep(title: 'Write journal', time: '7:30 AM', duration: '10 min'),
    RoutineStep(title: 'Plan the day', time: '7:40 AM', duration: '5 min'),
  ];

  setUp(() async {
    SharedPreferences.setMockInitialValues({});
    RoutineSessionController.instance.resetForTest();
  });

  Future<void> pumpMorning(
    WidgetTester tester, {
    bool withSavedSteps = true,
  }) async {
    final morningStorage = _TestRoutineStepsStorage(
      period: RoutinePeriod.morning,
      steps: withSavedSteps ? morningSteps : const [],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: RoutineScreen(
          period: RoutinePeriod.morning,
          progressStorage: _MemoryProgressStorage(),
          morningStepsStorage: morningStorage,
          eveningStepsStorage: _TestRoutineStepsStorage(
            period: RoutinePeriod.evening,
            steps: const [],
          ),
        ),
      ),
    );
    await tester.pumpAndSettle();
  }

  Future<void> swipeRight(WidgetTester tester, String title) async {
    final card = find.text(title);
    await tester.ensureVisible(card);
    await tester.drag(card, const Offset(500, 0));
    await tester.pumpAndSettle();
  }

  testWidgets('a new user sees an empty routine instead of sample steps', (
    tester,
  ) async {
    await pumpMorning(tester, withSavedSteps: false);

    expect(
      find.text(
        'No routine steps yet. Add steps in the routine editor to get started.',
      ),
      findsOneWidget,
    );
    expect(find.text('Drink water'), findsNothing);
    expect(find.byType(RoutineItemCard), findsNothing);
    expect(find.byType(CompletionBanner), findsNothing);
  });

  testWidgets('tapping a step opens it without ticking it', (tester) async {
    await pumpMorning(tester);

    final step = find.text('Write journal');
    await tester.ensureVisible(step);
    await tester.tap(step);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 500)); // page transition

    final title = tester.widget<Text>(
      find.byKey(const Key('routine-flow-step-title')),
    );
    expect(title.data, 'Write journal');
    expect(find.text('0/5', skipOffstage: false), findsOneWidget);
  });

  testWidgets('swiping ticks a step and Undo reverts it', (tester) async {
    await pumpMorning(tester);

    await swipeRight(tester, 'Write journal');
    expect(find.text('1/5'), findsOneWidget);
    final undo = find.widgetWithText(SnackBarAction, 'Undo');
    expect(undo, findsOneWidget);

    await tester.tap(undo);
    await tester.pumpAndSettle();
    expect(find.text('0/5'), findsOneWidget);
  });

  testWidgets('swiping a done step unticks it', (tester) async {
    await pumpMorning(tester);

    await swipeRight(tester, 'Drink water');
    expect(find.text('1/5'), findsOneWidget);
    // The other direction works too.
    final card = find.text('Drink water');
    await tester.drag(card, const Offset(-500, 0));
    await tester.pumpAndSettle();
    expect(find.text('0/5'), findsOneWidget);
  });

  testWidgets('ticks from an earlier day are cleared', (tester) async {
    SharedPreferences.setMockInitialValues({
      'routine_progress_morning': ['Drink water'],
      'routine_progress_day': '2000-01-01',
    });
    await pumpMorning(tester);
    expect(find.text('0/5'), findsOneWidget);
  });

  testWidgets('ticks from today are kept', (tester) async {
    SharedPreferences.setMockInitialValues({
      'routine_progress_morning': ['Drink water'],
      'routine_progress_day': const RoutineProgressStorage().progressDay(
        DateTime.now(),
      ),
    });
    await pumpMorning(tester);
    expect(find.text('1/5'), findsOneWidget);
  });

  testWidgets('tapping the circle ticks a step', (tester) async {
    await pumpMorning(tester);
    final circle = find.byKey(const Key('routine-step-done-3'));
    await tester.ensureVisible(circle);
    await tester.tap(circle);
    await tester.pumpAndSettle();
    expect(find.text('1/5'), findsOneWidget);
    expect(find.widgetWithText(SnackBarAction, 'Undo'), findsOneWidget);
  });
}

class _TestRoutineStepsStorage extends RoutineStepsStorage {
  _TestRoutineStepsStorage({required super.period, required this.steps});

  final List<RoutineStep> steps;

  @override
  Future<List<RoutineStep>> loadRoutineSteps() async => steps;

  @override
  List<RoutineStep> getRoutineSteps() => steps;
}

/// Keeps the history in memory, so widget tests never touch real files.
/// Today's ticks still use the mocked SharedPreferences.
class _MemoryProgressStorage extends RoutineProgressStorage {
  _MemoryProgressStorage();

  final _days = <RoutineDayRecord>[];

  @override
  Future<List<RoutineDayRecord>> loadHistory() async => List.of(_days);

  @override
  Future<void> saveDay(RoutineDayRecord record) async {
    _days
      ..removeWhere((day) => day.date == record.date)
      ..add(record);
  }
}

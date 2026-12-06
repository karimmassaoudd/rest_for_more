import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flutter_application_rest_for_more/screens/routines/routine_editor_evening.dart';
import 'package:flutter_application_rest_for_more/screens/routines/routine_editor_morning.dart';
import 'package:flutter_application_rest_for_more/theme/app_palette.dart';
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

  testWidgets('evening editor displays the default routine steps', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: const EveningPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Screen Curfew & Phone Away'), findsOneWidget);
  });

  testWidgets('morning editor displays the default routine steps', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: ThemeData(extensions: const [AppPalette.light]),
        home: const MorningPage(),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('Cold Water & Electrolytes'), findsOneWidget);
  });
}

import 'package:flutter/material.dart';
import 'package:flutter_application_rest_for_more/theme/app_palette.dart';
import 'package:flutter_application_rest_for_more/widgets/focus/profile_dialog.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  Future<void> pumpDialog(WidgetTester tester, ProfileDialog dialog) =>
      tester.pumpWidget(
        MaterialApp(
          theme: ThemeData(extensions: const [AppPalette.light]),
          home: Scaffold(body: dialog),
        ),
      );

  testWidgets('a name is required', (tester) async {
    await pumpDialog(
      tester,
      const ProfileDialog(title: 'New profile', confirmLabel: 'Create'),
    );

    await tester.tap(find.text('Create'));
    await tester.pump();

    expect(find.text('Enter a name.'), findsOneWidget);
  });

  testWidgets('built-in profiles keep their name', (tester) async {
    await pumpDialog(
      tester,
      const ProfileDialog(
        title: 'Edit profile',
        confirmLabel: 'Save',
        initialName: 'Read',
        nameLocked: true,
      ),
    );

    expect(find.text('Built-in profiles keep their name.'), findsOneWidget);
    expect(tester.widget<TextField>(find.byType(TextField)).enabled, isFalse);
  });

  testWidgets('an icon can be picked', (tester) async {
    await pumpDialog(
      tester,
      const ProfileDialog(title: 'New profile', confirmLabel: 'Create'),
    );

    await tester.tap(find.byKey(const Key('profile-icon-field')));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(const Key('icon-coffee')));
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.coffee_outlined), findsOneWidget);
  });
}

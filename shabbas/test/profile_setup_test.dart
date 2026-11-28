import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:shabbas/main.dart';

void main() {
  setUp(() {
    // No profile saved yet: a fresh install.
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('First launch shows profile setup, then lands on the meal plan',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(find.text("Let's set up your plan"), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextFormField, 'Name'), 'Harshada');
    await tester.enterText(find.widgetWithText(TextFormField, 'Weight (kg)'), '80');
    await tester.enterText(find.widgetWithText(TextFormField, 'Height (ft)'), '5');
    await tester.enterText(find.widgetWithText(TextFormField, 'Height (in)'), '6');
    await tester.enterText(find.widgetWithText(TextFormField, 'Target weight (kg)'), '70');
    await tester.enterText(
        find.widgetWithText(TextFormField, 'Water bottle capacity (L)'), '1');
    await tester.pumpAndSettle();

    // Live BMI preview appears once weight & height are filled.
    expect(find.textContaining('BMI'), findsOneWidget);

    await tester.scrollUntilVisible(
      find.text('Start my 9-week plan'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.tap(find.text('Start my 9-week plan'));
    await tester.pumpAndSettle();

    expect(find.text('Week 1 of 9'), findsOneWidget);
    expect(find.text('Monday'), findsOneWidget);

    // The profile was persisted for next launch.
    final prefs = await SharedPreferences.getInstance();
    expect(prefs.getString('user_profile'), isNotNull);
  });
}

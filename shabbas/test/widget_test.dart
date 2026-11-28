import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shabbas/models/user_profile.dart';

import 'package:shabbas/main.dart';

const _testProfile = UserProfile(
  name: 'Harshada',
  startWeightKg: 80,
  heightFeet: 5,
  heightInches: 6,
  targetWeightKg: 70,
  bottleCapacityLitre: 1,
);

void main() {
  setUp(() {
    // Seed a completed profile so the splash screen routes straight to
    // the meal plan screen instead of the first-launch setup screen.
    SharedPreferences.setMockInitialValues({
      'user_profile': jsonEncode(_testProfile.toJson()),
    });
  });

  testWidgets('Week meal plan shows all seven weekdays and shuffles',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    // Splash screen plays for ~4.3s before navigating to the meal plan screen.
    await tester.pumpAndSettle(const Duration(seconds: 5));

    final listFinder = find.byType(Scrollable).first;
    for (final day in const [
      'Monday',
      'Tuesday',
      'Wednesday',
      'Thursday',
      'Friday',
      'Saturday',
      'Sunday',
    ]) {
      await tester.scrollUntilVisible(find.text(day), 100, scrollable: listFinder);
      expect(find.text(day), findsOneWidget);
    }

    await tester.tap(find.byIcon(Icons.shuffle));
    await tester.pumpAndSettle();

    await tester.scrollUntilVisible(find.text('Monday'), -100, scrollable: listFinder);
    expect(find.text('Monday'), findsOneWidget);
  });

  testWidgets('Week navigator moves between the 9 program weeks',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle(const Duration(seconds: 5));

    expect(find.text('Week 1 of 9'), findsOneWidget);

    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();

    expect(find.text('Week 2 of 9'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous week'));
    await tester.pumpAndSettle();

    expect(find.text('Week 1 of 9'), findsOneWidget);
  });

  testWidgets('Grocery list ticks items away and shows shopping done',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.tap(find.byIcon(Icons.shopping_cart_outlined));
    await tester.pumpAndSettle();

    expect(find.byType(CheckboxListTile), findsWidgets);

    while (find.byType(CheckboxListTile).evaluate().isNotEmpty) {
      await tester.tap(find.byType(CheckboxListTile).first);
      await tester.pumpAndSettle();
    }

    expect(find.text('Shopping Done!'), findsOneWidget);
    expect(find.byType(CheckboxListTile), findsNothing);
  });

  testWidgets('Progress screen shows profile-driven BMI/target and tracks weekly status',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.tap(find.byIcon(Icons.monitor_weight_outlined));
    await tester.pumpAndSettle();

    // BMI and category computed straight from the seeded profile.
    expect(find.text('BMI'), findsOneWidget);
    expect(find.text('Overweight'), findsOneWidget);
    expect(find.text('70.0 kg'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Weight (kg)'), '78');
    await tester.pumpAndSettle();

    expect(find.byIcon(Icons.check_circle), findsOneWidget);

    await tester.tap(find.byTooltip('Next week'));
    await tester.pumpAndSettle();

    expect(find.text('Week 2 of 9'), findsOneWidget);
    expect(find.text('Week 2'), findsOneWidget);
  });

  testWidgets('Water intake uses the profile bottle size and totals in litres',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.tap(find.byIcon(Icons.water_drop_outlined));
    await tester.pumpAndSettle();

    expect(find.text('Bottle size: 1.0 L'), findsOneWidget);

    await tester.enterText(find.widgetWithText(TextField, 'Bottles').first, '3');
    await tester.pumpAndSettle();

    expect(find.text('3.0 L'), findsWidgets);

    await tester.scrollUntilVisible(
      find.textContaining('Week total:'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Week total: 3.0 L'), findsOneWidget);
  });

  testWidgets('Tapping a meal photo slot offers camera and gallery',
      (tester) async {
    await tester.pumpWidget(const MyApp());
    await tester.pumpAndSettle(const Duration(seconds: 5));

    await tester.scrollUntilVisible(find.text('Monday'), 100,
        scrollable: find.byType(Scrollable).first);
    await tester.tap(find.text('Monday'));
    await tester.pumpAndSettle();

    await tester.tap(find.byIcon(Icons.add_a_photo_outlined).first);
    await tester.pumpAndSettle();

    expect(find.text('Take photo'), findsOneWidget);
    expect(find.text('Choose from gallery'), findsOneWidget);
  });
}

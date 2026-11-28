import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shabbas/data/meal_image_picker.dart';
import 'package:shabbas/models/user_profile.dart';
import 'package:shabbas/ui/screens/week_meal_plan_screen.dart';

class _FakeImagePicker extends MealImagePicker {
  const _FakeImagePicker();

  @override
  Future<String?> pick(ImageSource source) async => '/fake/path/photo.jpg';
}

const _testProfile = UserProfile(
  name: 'Test User',
  startWeightKg: 80,
  heightFeet: 5,
  heightInches: 6,
  targetWeightKg: 70,
  bottleCapacityLitre: 1,
);

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Export day button appears only after a meal photo is added',
      (tester) async {
    await tester.pumpWidget(
      MaterialApp(
        home: WeekMealPlanScreen(
          today: DateTime(2026, 11, 30),
          profile: _testProfile,
          imagePicker: const _FakeImagePicker(),
        ),
      ),
    );
    await tester.pumpAndSettle();

    await tester.tap(find.text('Monday'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Export day report'), findsNothing);

    await tester.tap(find.byIcon(Icons.add_a_photo_outlined).first);
    await tester.pumpAndSettle();
    await tester.tap(find.text('Choose from gallery'));
    await tester.pumpAndSettle();

    expect(find.byTooltip('Export day report'), findsOneWidget);
  });
}

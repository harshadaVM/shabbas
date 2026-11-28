import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:shabbas/data/meal_image_picker.dart';
import 'package:shabbas/ui/screens/medicine_screen.dart';

class _FakeImagePicker extends MealImagePicker {
  const _FakeImagePicker();

  @override
  Future<String?> pick(ImageSource source) async => '/fake/path/medicine.jpg';
}

void main() {
  setUp(() {
    SharedPreferences.setMockInitialValues({});
  });

  testWidgets('Adding a medicine reminder shows it with its alarm time',
      (tester) async {
    await tester.pumpWidget(
      const MaterialApp(
        home: MedicineScreen(imagePicker: _FakeImagePicker()),
      ),
    );
    await tester.pumpAndSettle();

    expect(find.text('No medicine reminders yet. Tap the icon above to add one.'),
        findsOneWidget);

    await tester.tap(find.text('Tap to add a medicine reminder'));
    await tester.pumpAndSettle();

    await tester.enterText(find.widgetWithText(TextField, 'Medicine name'), 'Vitamin D');

    await tester.tap(find.text('Alarm time'));
    await tester.pumpAndSettle();
    await tester.tap(find.text('OK'));
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await tester.pumpAndSettle();

    expect(find.text('No medicine reminders yet. Tap the icon above to add one.'),
        findsNothing);
    expect(find.text('Vitamin D'), findsOneWidget);
    expect(find.textContaining('Daily at'), findsOneWidget);

    await tester.tap(find.byTooltip('Delete reminder'));
    await tester.pumpAndSettle();

    expect(find.text('Vitamin D'), findsNothing);
  });
}

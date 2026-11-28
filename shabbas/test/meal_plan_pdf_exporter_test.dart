import 'package:flutter_test/flutter_test.dart';
import 'package:shabbas/data/meal_plan_generator.dart';
import 'package:shabbas/data/meal_plan_pdf_exporter.dart';

void main() {
  test('builds a non-empty PDF for a generated week with no photos', () async {
    final week = MealPlanGenerator().generateWeek(DateTime(2026, 11, 30));
    const exporter = MealPlanPdfExporter();

    final bytes = await exporter.build(week: week, photoPathsByKey: const {});

    expect(bytes, isNotEmpty);
    // PDF files start with the "%PDF" magic header.
    expect(String.fromCharCodes(bytes.take(4)), '%PDF');
  });
}

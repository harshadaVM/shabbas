import 'dart:io';
import 'dart:typed_data';

import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;

import '../models/day_meal_plan.dart';
import 'date_formatting.dart';

/// Builds a PDF of a week's (or a single day's) meal plan, including
/// each meal's photo where one was captured. Pure document building,
/// no UI.
class MealPlanPdfExporter {
  const MealPlanPdfExporter();

  Future<Uint8List> build({
    required List<DayMealPlan> week,
    required Map<String, String> photoPathsByKey,
  }) async {
    final doc = pw.Document();
    final weekLabel = _weekLabel(week.first.date, week.last.date);

    for (var dayIndex = 0; dayIndex < week.length; dayIndex++) {
      doc.addPage(
        pw.MultiPage(
          build: (context) => _dayContent(
            weekLabel: weekLabel,
            day: week[dayIndex],
            dayIndex: dayIndex,
            photoPathsByKey: photoPathsByKey,
          ),
        ),
      );
    }

    return doc.save();
  }

  /// Builds a PDF for just one day of the week (still labelled with
  /// which week it belongs to).
  Future<Uint8List> buildDay({
    required DayMealPlan day,
    required int dayIndex,
    required DateTime weekStart,
    required DateTime weekEnd,
    required Map<String, String> photoPathsByKey,
  }) async {
    final doc = pw.Document();
    doc.addPage(
      pw.MultiPage(
        build: (context) => _dayContent(
          weekLabel: _weekLabel(weekStart, weekEnd),
          day: day,
          dayIndex: dayIndex,
          photoPathsByKey: photoPathsByKey,
        ),
      ),
    );
    return doc.save();
  }

  String _weekLabel(DateTime start, DateTime end) =>
      'Week of ${formatDate(start)} - ${formatDate(end)}';

  List<pw.Widget> _dayContent({
    required String weekLabel,
    required DayMealPlan day,
    required int dayIndex,
    required Map<String, String> photoPathsByKey,
  }) {
    return [
      pw.Text(weekLabel, style: const pw.TextStyle(fontSize: 12, color: PdfColors.grey700)),
      pw.SizedBox(height: 4),
      pw.Text(
        '${weekdayName(day.date)}, ${formatDate(day.date)}',
        style: pw.TextStyle(fontSize: 20, fontWeight: pw.FontWeight.bold),
      ),
      pw.Divider(),
      for (final entry in day.entries)
        _mealBlock(
          label: entry.key,
          value: entry.value,
          imagePath: photoPathsByKey['$dayIndex|${entry.key}'],
        ),
    ];
  }

  pw.Widget _mealBlock({
    required String label,
    required String value,
    String? imagePath,
  }) {
    return pw.Padding(
      padding: const pw.EdgeInsets.only(bottom: 12),
      child: pw.Column(
        crossAxisAlignment: pw.CrossAxisAlignment.start,
        children: [
          pw.Text(label, style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 13)),
          pw.SizedBox(height: 2),
          pw.Text(value, style: const pw.TextStyle(fontSize: 11)),
          if (imagePath != null) ...[
            pw.SizedBox(height: 6),
            pw.Image(
              pw.MemoryImage(File(imagePath).readAsBytesSync()),
              height: 120,
              fit: pw.BoxFit.cover,
            ),
          ],
        ],
      ),
    );
  }
}

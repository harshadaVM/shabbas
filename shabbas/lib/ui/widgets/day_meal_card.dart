import 'package:flutter/material.dart';

import '../../data/date_formatting.dart';
import '../../models/day_meal_plan.dart';
import 'meal_row.dart';

class DayMealCard extends StatelessWidget {
  final DayMealPlan plan;
  final bool initiallyExpanded;
  final Map<String, String> photosByLabel;
  final ValueChanged<String> onPickImage;
  final VoidCallback onExportDay;

  const DayMealCard({
    super.key,
    required this.plan,
    required this.photosByLabel,
    required this.onPickImage,
    required this.onExportDay,
    this.initiallyExpanded = false,
  });

  @override
  Widget build(BuildContext context) {
    final hasPhotos = photosByLabel.isNotEmpty;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Theme(
        data: Theme.of(context).copyWith(dividerColor: Colors.transparent),
        child: ExpansionTile(
          initiallyExpanded: initiallyExpanded,
          title: Row(
            children: [
              Expanded(
                child: Text(
                  weekdayName(plan.date),
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
              if (hasPhotos)
                IconButton(
                  tooltip: 'Export day report',
                  icon: const Icon(Icons.picture_as_pdf_outlined),
                  onPressed: onExportDay,
                ),
            ],
          ),
          subtitle: Text(formatDate(plan.date)),
          childrenPadding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
          expandedCrossAxisAlignment: CrossAxisAlignment.start,
          children: [
            for (final entry in plan.entries)
              MealRow(
                label: entry.key,
                value: entry.value,
                imagePath: photosByLabel[entry.key],
                onTapImage: () => onPickImage(entry.key),
              ),
          ],
        ),
      ),
    );
  }
}

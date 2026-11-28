import 'package:flutter/material.dart';

import '../../data/bmi_calculator.dart';
import '../../models/user_profile.dart';

/// Read-only BMI summary computed from the one-time profile plus
/// whichever weight was most recently logged for the program.
class BmiSummaryCard extends StatelessWidget {
  final UserProfile profile;
  final double currentWeightKg;

  const BmiSummaryCard({
    super.key,
    required this.profile,
    required this.currentWeightKg,
  });

  @override
  Widget build(BuildContext context) {
    const calculator = BmiCalculator();
    final bmi = calculator.calculate(
      weightKg: currentWeightKg,
      heightFeet: profile.heightFeet,
      heightInches: profile.heightInches,
    );
    final category = calculator.category(bmi);
    final textTheme = Theme.of(context).textTheme;

    return Card(
      margin: const EdgeInsets.all(12),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Hi, ${profile.name}', style: textTheme.titleMedium),
                  const SizedBox(height: 4),
                  Text(
                    'Height ${profile.heightFeet}ft ${profile.heightInches}in · '
                    'Current ${currentWeightKg.toStringAsFixed(1)} kg',
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text('BMI', style: textTheme.labelSmall),
                Text(bmi.toStringAsFixed(1), style: textTheme.headlineSmall),
                Text(category, style: textTheme.bodySmall),
              ],
            ),
          ],
        ),
      ),
    );
  }
}

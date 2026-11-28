import 'package:flutter/material.dart';

/// Read-only progress bar toward the one-time target weight, animated
/// whenever the latest logged weight changes.
class TargetProgressCard extends StatelessWidget {
  final double targetWeightKg;
  final double progressFraction;
  final double currentWeightKg;

  const TargetProgressCard({
    super.key,
    required this.targetWeightKg,
    required this.progressFraction,
    required this.currentWeightKg,
  });

  @override
  Widget build(BuildContext context) {
    final textTheme = Theme.of(context).textTheme;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text('Target Weight', style: textTheme.titleMedium),
                Text('${targetWeightKg.toStringAsFixed(1)} kg', style: textTheme.titleMedium),
              ],
            ),
            const SizedBox(height: 16),
            TweenAnimationBuilder<double>(
              tween: Tween(begin: 0, end: progressFraction),
              duration: const Duration(milliseconds: 500),
              curve: Curves.easeOutCubic,
              builder: (context, value, _) => ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(value: value, minHeight: 10),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              '${(progressFraction * 100).toStringAsFixed(0)}% to target '
              '(current: ${currentWeightKg.toStringAsFixed(1)} kg)',
              style: textTheme.bodySmall,
            ),
          ],
        ),
      ),
    );
  }
}

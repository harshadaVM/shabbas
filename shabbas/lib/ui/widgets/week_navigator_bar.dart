import 'package:flutter/material.dart';

/// Compact "< Week X of N >" header used to move between the program's
/// fixed weeks on the meal plan, progress and water intake screens.
class WeekNavigatorBar extends StatelessWidget {
  final int weekIndex;
  final int totalWeeks;
  final String dateRangeLabel;
  final ValueChanged<int> onWeekChanged;

  const WeekNavigatorBar({
    super.key,
    required this.weekIndex,
    required this.totalWeeks,
    required this.dateRangeLabel,
    required this.onWeekChanged,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final canGoBack = weekIndex > 0;
    final canGoForward = weekIndex < totalWeeks - 1;

    return Container(
      margin: const EdgeInsets.fromLTRB(12, 8, 12, 4),
      decoration: BoxDecoration(
        color: theme.colorScheme.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Previous week',
            onPressed: canGoBack ? () => onWeekChanged(weekIndex - 1) : null,
            icon: const Icon(Icons.chevron_left),
          ),
          Expanded(
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 220),
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: SizeTransition(
                  sizeFactor: animation,
                  axis: Axis.horizontal,
                  child: child,
                ),
              ),
              child: Column(
                key: ValueKey(weekIndex),
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'Week ${weekIndex + 1} of $totalWeeks',
                    style: theme.textTheme.titleMedium,
                    textAlign: TextAlign.center,
                  ),
                  Text(
                    dateRangeLabel,
                    style: theme.textTheme.bodySmall,
                    textAlign: TextAlign.center,
                  ),
                ],
              ),
            ),
          ),
          IconButton(
            tooltip: 'Next week',
            onPressed: canGoForward ? () => onWeekChanged(weekIndex + 1) : null,
            icon: const Icon(Icons.chevron_right),
          ),
        ],
      ),
    );
  }
}

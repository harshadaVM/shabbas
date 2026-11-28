import 'package:flutter/material.dart';

import '../../theme/shabbas_colors.dart';

/// Shown between two logged cycles to highlight the number of
/// period-free days separating them, using a dashed teal rule so it
/// reads as distinct from the orange period cards above and below it.
class CycleGapDivider extends StatelessWidget {
  final int gapDays;

  const CycleGapDivider({super.key, required this.gapDays});

  @override
  Widget build(BuildContext context) {
    final overlapping = gapDays < 0;
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 6),
      child: Row(
        children: [
          const Expanded(child: _DashedLine()),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 10),
            child: Text(
              overlapping ? 'Overlapping dates' : 'Gap: $gapDays day${gapDays == 1 ? '' : 's'}',
              style: Theme.of(context).textTheme.labelMedium?.copyWith(
                    color: overlapping
                        ? Theme.of(context).colorScheme.error
                        : ShabbasColors.teal,
                  ),
            ),
          ),
          const Expanded(child: _DashedLine()),
        ],
      ),
    );
  }
}

class _DashedLine extends StatelessWidget {
  const _DashedLine();

  @override
  Widget build(BuildContext context) {
    const dashWidth = 5.0;
    const dashSpace = 4.0;
    return LayoutBuilder(
      builder: (context, constraints) {
        final dashCount = (constraints.maxWidth / (dashWidth + dashSpace)).floor();
        return SizedBox(
          height: 1,
          child: Row(
            children: List.generate(
              dashCount < 0 ? 0 : dashCount,
              (_) => Padding(
                padding: const EdgeInsets.only(right: dashSpace),
                child: Container(
                  width: dashWidth,
                  height: 1,
                  color: ShabbasColors.teal.withValues(alpha: 0.5),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

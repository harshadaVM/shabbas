import 'package:flutter/material.dart';

import '../../data/date_formatting.dart';
import '../../models/menstrual_cycle.dart';
import '../../theme/shabbas_colors.dart';

/// Shows one logged cycle: its date range and a flow text field for
/// every day in between. Styled with an orange outline/tint so the
/// period days stand out from the surrounding gap.
class CycleEntryCard extends StatefulWidget {
  final MenstrualCycle cycle;
  final ValueChanged<Map<String, String>>? onFlowChanged;
  final VoidCallback? onDelete;

  const CycleEntryCard({
    super.key,
    required this.cycle,
    this.onFlowChanged,
    this.onDelete,
  });

  @override
  State<CycleEntryCard> createState() => _CycleEntryCardState();
}

class _CycleEntryCardState extends State<CycleEntryCard> {
  late final Map<String, String> _flow;
  late final Map<String, TextEditingController> _controllers;

  @override
  void initState() {
    super.initState();
    _flow = Map.of(widget.cycle.flowByDateKey);
    _controllers = {
      for (final date in _days)
        _keyFor(date): TextEditingController(text: _flow[_keyFor(date)] ?? ''),
    };
  }

  @override
  void dispose() {
    for (final controller in _controllers.values) {
      controller.dispose();
    }
    super.dispose();
  }

  List<DateTime> get _days {
    final cycle = widget.cycle;
    return List.generate(
      cycle.lengthInDays,
      (i) => cycle.startDate.add(Duration(days: i)),
    );
  }

  String _keyFor(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  void _onDayChanged(String key, String value) {
    _flow[key] = value;
    widget.onFlowChanged?.call(Map.of(_flow));
  }

  @override
  Widget build(BuildContext context) {
    final cycle = widget.cycle;
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      color: ShabbasColors.orange.withValues(alpha: 0.10),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(12),
        side: const BorderSide(color: ShabbasColors.orange, width: 1.5),
      ),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    '${formatDate(cycle.startDate)} - ${formatDate(cycle.endDate)}',
                    style: Theme.of(context).textTheme.titleMedium,
                  ),
                ),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: ShabbasColors.orange,
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Text(
                    '${cycle.lengthInDays} day${cycle.lengthInDays == 1 ? '' : 's'}',
                    style: Theme.of(context).textTheme.labelMedium?.copyWith(
                          color: ShabbasColors.white,
                        ),
                  ),
                ),
                if (widget.onDelete != null)
                  IconButton(
                    tooltip: 'Delete cycle',
                    icon: const Icon(Icons.delete_outline, size: 20),
                    onPressed: widget.onDelete,
                  ),
              ],
            ),
            const SizedBox(height: 4),
            for (final date in _days)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 4),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(
                      width: 108,
                      child: Text(
                        '${weekdayName(date)}, ${formatDate(date)}',
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: TextField(
                        controller: _controllers[_keyFor(date)],
                        decoration: const InputDecoration(
                          labelText: 'Flow',
                          isDense: true,
                        ),
                        onChanged: (value) => _onDayChanged(_keyFor(date), value),
                      ),
                    ),
                  ],
                ),
              ),
          ],
        ),
      ),
    );
  }
}

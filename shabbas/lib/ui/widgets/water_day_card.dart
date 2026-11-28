import 'package:flutter/material.dart';

import '../../data/date_formatting.dart';
import '../../data/water_intake_calculator.dart';

class WaterDayCard extends StatefulWidget {
  final DateTime date;
  final double bottleCapacityLitre;
  final int initialBottles;
  final ValueChanged<int> onBottlesChanged;

  const WaterDayCard({
    super.key,
    required this.date,
    required this.bottleCapacityLitre,
    required this.initialBottles,
    required this.onBottlesChanged,
  });

  @override
  State<WaterDayCard> createState() => _WaterDayCardState();
}

class _WaterDayCardState extends State<WaterDayCard> {
  static const _calculator = WaterIntakeCalculator();

  late final TextEditingController _bottles;

  @override
  void initState() {
    super.initState();
    _bottles = TextEditingController(
      text: widget.initialBottles == 0 ? '' : widget.initialBottles.toString(),
    );
  }

  @override
  void dispose() {
    _bottles.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final bottles = int.tryParse(_bottles.text) ?? 0;
    final totalLitres = _calculator.totalLitres(
      bottleCapacityLitre: widget.bottleCapacityLitre,
      bottles: bottles,
    );

    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Row(
          children: [
            Expanded(
              flex: 2,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    weekdayName(widget.date),
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  Text(formatDate(widget.date)),
                ],
              ),
            ),
            SizedBox(
              width: 90,
              child: TextField(
                controller: _bottles,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(labelText: 'Bottles'),
                onChanged: (value) {
                  setState(() {});
                  widget.onBottlesChanged(int.tryParse(value) ?? 0);
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              flex: 2,
              child: Text(
                '${totalLitres.toStringAsFixed(1)} L',
                textAlign: TextAlign.end,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

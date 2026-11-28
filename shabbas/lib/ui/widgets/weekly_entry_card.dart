import 'package:flutter/material.dart';

import '../../data/progress_calculator.dart';
import '../../models/weekly_entry.dart';
import '../../theme/shabbas_colors.dart';

class WeeklyEntryCard extends StatefulWidget {
  final int weekNumber;
  final WeeklyEntry? initialEntry;
  final double? previousWeightKg;
  final double? targetWeightKg;
  final ValueChanged<WeeklyEntry?> onChanged;

  const WeeklyEntryCard({
    super.key,
    required this.weekNumber,
    this.initialEntry,
    required this.previousWeightKg,
    required this.targetWeightKg,
    required this.onChanged,
  });

  @override
  State<WeeklyEntryCard> createState() => _WeeklyEntryCardState();
}

class _WeeklyEntryCardState extends State<WeeklyEntryCard> {
  static const _calculator = ProgressCalculator();

  final _weight = TextEditingController();
  final _waist = TextEditingController();
  final _chest = TextEditingController();
  final _hips = TextEditingController();
  final _arms = TextEditingController();
  final _thighs = TextEditingController();

  @override
  void initState() {
    super.initState();
    final entry = widget.initialEntry;
    if (entry != null) {
      _weight.text = _trimZero(entry.weightKg);
      _waist.text = entry.waistIn == 0 ? '' : _trimZero(entry.waistIn);
      _chest.text = entry.chestIn == 0 ? '' : _trimZero(entry.chestIn);
      _hips.text = entry.hipsIn == 0 ? '' : _trimZero(entry.hipsIn);
      _arms.text = entry.armsIn == 0 ? '' : _trimZero(entry.armsIn);
      _thighs.text = entry.thighsIn == 0 ? '' : _trimZero(entry.thighsIn);
    }
  }

  String _trimZero(double value) =>
      value == value.roundToDouble() ? value.toStringAsFixed(0) : value.toString();

  @override
  void dispose() {
    _weight.dispose();
    _waist.dispose();
    _chest.dispose();
    _hips.dispose();
    _arms.dispose();
    _thighs.dispose();
    super.dispose();
  }

  void _emitChange() {
    setState(() {});
    widget.onChanged(_buildEntry());
  }

  WeeklyEntry? _buildEntry() {
    final weight = double.tryParse(_weight.text);
    if (weight == null) return null;
    return WeeklyEntry(
      weekNumber: widget.weekNumber,
      weightKg: weight,
      waistIn: double.tryParse(_waist.text) ?? 0,
      chestIn: double.tryParse(_chest.text) ?? 0,
      hipsIn: double.tryParse(_hips.text) ?? 0,
      armsIn: double.tryParse(_arms.text) ?? 0,
      thighsIn: double.tryParse(_thighs.text) ?? 0,
    );
  }

  @override
  Widget build(BuildContext context) {
    final weight = double.tryParse(_weight.text);
    bool? onTrack;
    if (weight != null &&
        widget.previousWeightKg != null &&
        widget.targetWeightKg != null) {
      onTrack = _calculator.isOnTrack(
        previousWeightKg: widget.previousWeightKg!,
        currentWeightKg: weight,
        targetWeightKg: widget.targetWeightKg!,
      );
    }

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
                Text(
                  'Week ${widget.weekNumber}',
                  style: const TextStyle(fontWeight: FontWeight.bold),
                ),
                if (onTrack != null)
                  Icon(
                    onTrack ? Icons.check_circle : Icons.cancel,
                    color: onTrack ? ShabbasColors.amber : ShabbasColors.orange,
                  ),
              ],
            ),
            const SizedBox(height: 8),
            TextField(
              controller: _weight,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: const InputDecoration(labelText: 'Weight (kg)'),
              onChanged: (_) => _emitChange(),
            ),
            const SizedBox(height: 12),
            Text('Body measurements (inch)', style: Theme.of(context).textTheme.labelLarge),
            const SizedBox(height: 4),
            Wrap(
              spacing: 12,
              runSpacing: 8,
              children: [
                _measurementField('Waist', _waist),
                _measurementField('Chest', _chest),
                _measurementField('Hips', _hips),
                _measurementField('Arms', _arms),
                _measurementField('Thighs', _thighs),
              ],
            ),
          ],
        ),
      ),
    );
  }

  Widget _measurementField(String label, TextEditingController controller) {
    return SizedBox(
      width: 100,
      child: TextField(
        controller: controller,
        keyboardType: const TextInputType.numberWithOptions(decimal: true),
        decoration: InputDecoration(labelText: label),
        onChanged: (_) => _emitChange(),
      ),
    );
  }
}

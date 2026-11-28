import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/date_formatting.dart';
import '../../data/menstrual_cycle_repository.dart';
import '../../models/menstrual_cycle.dart';
import '../widgets/cycle_entry_card.dart';
import '../widgets/cycle_gap_divider.dart';

class CycleTrackerScreen extends StatefulWidget {
  final DateTime today;
  final MenstrualCycleRepository repository;

  const CycleTrackerScreen({
    super.key,
    required this.today,
    this.repository = const MenstrualCycleRepository(),
  });

  @override
  State<CycleTrackerScreen> createState() => _CycleTrackerScreenState();
}

class _CycleTrackerScreenState extends State<CycleTrackerScreen> {
  List<MenstrualCycle> _cycles = [];
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _load();
  }

  Future<void> _load() async {
    final cycles = await widget.repository.load();
    if (!mounted) return;
    setState(() {
      _cycles = cycles;
      _loading = false;
    });
  }

  void _onFlowChanged(MenstrualCycle cycle, Map<String, String> flow) {
    final index = _cycles.indexOf(cycle);
    if (index == -1) return;
    _cycles[index] = cycle.copyWith(flowByDateKey: flow);
    widget.repository.save(_cycles);
  }

  void _deleteCycle(MenstrualCycle cycle) {
    setState(() => _cycles = _cycles.where((c) => c != cycle).toList());
    widget.repository.save(_cycles);
  }

  Future<void> _addCycle() async {
    final added = await showModalBottomSheet<MenstrualCycle>(
      context: context,
      isScrollControlled: true,
      builder: (ctx) => _AddCycleSheet(lastDate: widget.today),
    );
    if (added == null) return;
    setState(() => _cycles = [..._cycles, added]);
    widget.repository.save(_cycles);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final sorted = [..._cycles]..sort((a, b) => a.startDate.compareTo(b.startDate));

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/brand/feature-icons/icon-cycle.svg', width: 40, height: 40),
            const SizedBox(width: 12),
            const Text('Cycle Tracker'),
          ],
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _addCycle,
        icon: const Icon(Icons.add),
        label: const Text('Log period'),
      ),
      body: sorted.isEmpty
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'No periods logged yet.\nTap "Log period" to add a start and end date.',
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
              ),
            )
          : ListView.builder(
              padding: const EdgeInsets.only(top: 8, bottom: 96),
              itemCount: sorted.length * 2 - 1,
              itemBuilder: (context, index) {
                if (index.isEven) {
                  final cycle = sorted[index ~/ 2];
                  return CycleEntryCard(
                    key: ValueKey(cycle.startDate),
                    cycle: cycle,
                    onFlowChanged: (flow) => _onFlowChanged(cycle, flow),
                    onDelete: () => _deleteCycle(cycle),
                  );
                }
                final previous = sorted[(index - 1) ~/ 2];
                final next = sorted[(index + 1) ~/ 2];
                return CycleGapDivider(gapDays: previous.gapBeforeNext(next));
              },
            ),
    );
  }
}

class _AddCycleSheet extends StatefulWidget {
  final DateTime lastDate;

  const _AddCycleSheet({required this.lastDate});

  @override
  State<_AddCycleSheet> createState() => _AddCycleSheetState();
}

class _AddCycleSheetState extends State<_AddCycleSheet> {
  DateTime? _start;
  DateTime? _end;

  Future<void> _pickStart() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _start ?? widget.lastDate,
      firstDate: DateTime(2000),
      lastDate: widget.lastDate,
    );
    if (picked == null) return;
    setState(() {
      _start = DateTime(picked.year, picked.month, picked.day);
      if (_end != null && _end!.isBefore(_start!)) _end = null;
    });
  }

  Future<void> _pickEnd() async {
    final start = _start;
    final picked = await showDatePicker(
      context: context,
      initialDate: _end ?? start ?? widget.lastDate,
      firstDate: start ?? DateTime(2000),
      lastDate: widget.lastDate,
    );
    if (picked == null) return;
    setState(() => _end = DateTime(picked.year, picked.month, picked.day));
  }

  @override
  Widget build(BuildContext context) {
    final start = _start;
    final end = _end;
    final canSave = start != null && end != null && !end.isBefore(start);

    return Padding(
      padding: EdgeInsets.fromLTRB(16, 16, 16, 16 + MediaQuery.of(context).viewInsets.bottom),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Log period', style: Theme.of(context).textTheme.titleLarge),
          const SizedBox(height: 16),
          OutlinedButton.icon(
            onPressed: _pickStart,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(start == null ? 'Start date' : formatDate(start)),
          ),
          const SizedBox(height: 8),
          OutlinedButton.icon(
            onPressed: _pickEnd,
            icon: const Icon(Icons.calendar_today_outlined),
            label: Text(end == null ? 'End date' : formatDate(end)),
          ),
          const SizedBox(height: 16),
          ElevatedButton(
            onPressed: canSave
                ? () => Navigator.of(context).pop(
                      MenstrualCycle(startDate: start, endDate: end),
                    )
                : null,
            child: const Text('Save'),
          ),
        ],
      ),
    );
  }
}

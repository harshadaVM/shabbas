import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/date_formatting.dart';
import '../../data/program_calendar.dart';
import '../../data/progress_calculator.dart';
import '../../data/weekly_entries_repository.dart';
import '../../models/user_profile.dart';
import '../../models/weekly_entry.dart';
import '../widgets/bmi_summary_card.dart';
import '../widgets/target_progress_card.dart';
import '../widgets/week_navigator_bar.dart';
import '../widgets/weekly_entry_card.dart';

class ProgressScreen extends StatefulWidget {
  final UserProfile profile;
  final DateTime today;
  final WeeklyEntriesRepository repository;

  const ProgressScreen({
    super.key,
    required this.profile,
    required this.today,
    this.repository = const WeeklyEntriesRepository(),
  });

  @override
  State<ProgressScreen> createState() => _ProgressScreenState();
}

class _ProgressScreenState extends State<ProgressScreen> {
  static const _progressCalculator = ProgressCalculator();

  late int _weekIndex;
  Map<int, WeeklyEntry> _entries = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _weekIndex = ProgramCalendar.weekIndexForDate(widget.today);
    _load();
  }

  Future<void> _load() async {
    final entries = await widget.repository.load();
    if (!mounted) return;
    setState(() {
      _entries = entries;
      _loading = false;
    });
  }

  double get _overallLatestWeight {
    for (var i = ProgramCalendar.totalWeeks - 1; i >= 0; i--) {
      final entry = _entries[i];
      if (entry != null) return entry.weightKg;
    }
    return widget.profile.startWeightKg;
  }

  double? _previousWeightFor(int weekIndex) {
    for (var i = weekIndex - 1; i >= 0; i--) {
      final entry = _entries[i];
      if (entry != null) return entry.weightKg;
    }
    return widget.profile.startWeightKg;
  }

  void _onEntryChanged(WeeklyEntry? entry) {
    setState(() {
      if (entry == null) {
        _entries.remove(_weekIndex);
      } else {
        _entries[_weekIndex] = entry;
      }
    });
    widget.repository.save(_entries);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final target = widget.profile.targetWeightKg;
    final current = _overallLatestWeight;
    final progress = _progressCalculator.progressFraction(
      startWeightKg: widget.profile.startWeightKg,
      targetWeightKg: target,
      currentWeightKg: current,
    );
    final monday = ProgramCalendar.mondayForWeek(_weekIndex);
    final sunday = ProgramCalendar.sundayForWeek(_weekIndex);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/brand/feature-icons/icon-cycle.svg', width: 40, height: 40),
            const SizedBox(width: 12),
            const Text('Weight & Body Progress'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          BmiSummaryCard(profile: widget.profile, currentWeightKg: current),
          TargetProgressCard(
            targetWeightKg: target,
            progressFraction: progress,
            currentWeightKg: current,
          ),
          WeekNavigatorBar(
            weekIndex: _weekIndex,
            totalWeeks: ProgramCalendar.totalWeeks,
            dateRangeLabel: '${formatDate(monday)} - ${formatDate(sunday)}',
            onWeekChanged: (i) => setState(() => _weekIndex = i),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: WeeklyEntryCard(
              key: ValueKey(_weekIndex),
              weekNumber: _weekIndex + 1,
              initialEntry: _entries[_weekIndex],
              previousWeightKg: _previousWeightFor(_weekIndex),
              targetWeightKg: target,
              onChanged: _onEntryChanged,
            ),
          ),
        ],
      ),
    );
  }
}

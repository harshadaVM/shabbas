import 'package:flutter/material.dart';
import 'package:flutter_svg/flutter_svg.dart';

import '../../data/date_formatting.dart';
import '../../data/program_calendar.dart';
import '../../data/water_intake_calculator.dart';
import '../../data/water_log_repository.dart';
import '../../models/user_profile.dart';
import '../widgets/water_day_card.dart';
import '../widgets/week_navigator_bar.dart';

class WaterIntakeScreen extends StatefulWidget {
  final UserProfile profile;
  final DateTime today;
  final WaterLogRepository repository;

  const WaterIntakeScreen({
    super.key,
    required this.profile,
    required this.today,
    this.repository = const WaterLogRepository(),
  });

  @override
  State<WaterIntakeScreen> createState() => _WaterIntakeScreenState();
}

class _WaterIntakeScreenState extends State<WaterIntakeScreen> {
  static const _calculator = WaterIntakeCalculator();

  late int _weekIndex;
  Map<String, int> _bottlesByDateKey = {};
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _weekIndex = ProgramCalendar.weekIndexForDate(widget.today);
    _load();
  }

  Future<void> _load() async {
    final data = await widget.repository.load();
    if (!mounted) return;
    setState(() {
      _bottlesByDateKey = data;
      _loading = false;
    });
  }

  List<DateTime> get _weekDates {
    final monday = ProgramCalendar.mondayForWeek(_weekIndex);
    return List.generate(7, (i) => monday.add(Duration(days: i)));
  }

  double get _weekTotalLitres {
    var total = 0.0;
    for (final date in _weekDates) {
      final bottles = _bottlesByDateKey[widget.repository.keyFor(date)] ?? 0;
      total += _calculator.totalLitres(
        bottleCapacityLitre: widget.profile.bottleCapacityLitre,
        bottles: bottles,
      );
    }
    return total;
  }

  void _onBottlesChanged(DateTime date, int bottles) {
    final key = widget.repository.keyFor(date);
    setState(() {
      if (bottles == 0) {
        _bottlesByDateKey.remove(key);
      } else {
        _bottlesByDateKey[key] = bottles;
      }
    });
    widget.repository.save(_bottlesByDateKey);
  }

  @override
  Widget build(BuildContext context) {
    if (_loading) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final monday = ProgramCalendar.mondayForWeek(_weekIndex);
    final sunday = ProgramCalendar.sundayForWeek(_weekIndex);

    return Scaffold(
      appBar: AppBar(
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            SvgPicture.asset('assets/brand/feature-icons/icon-water.svg', width: 40, height: 40),
            const SizedBox(width: 12),
            const Text('Water Intake'),
          ],
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.only(bottom: 24),
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 8, 16, 0),
            child: Text(
              'Bottle size: ${widget.profile.bottleCapacityLitre.toStringAsFixed(1)} L',
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          WeekNavigatorBar(
            weekIndex: _weekIndex,
            totalWeeks: ProgramCalendar.totalWeeks,
            dateRangeLabel: '${formatDate(monday)} - ${formatDate(sunday)}',
            onWeekChanged: (i) => setState(() => _weekIndex = i),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 4),
            child: Text(
              'Daily intake (fill in at end of day)',
              style: Theme.of(context).textTheme.titleMedium,
            ),
          ),
          AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: Column(
              key: ValueKey(_weekIndex),
              children: [
                for (final date in _weekDates)
                  WaterDayCard(
                    key: ValueKey(date),
                    date: date,
                    bottleCapacityLitre: widget.profile.bottleCapacityLitre,
                    initialBottles: _bottlesByDateKey[widget.repository.keyFor(date)] ?? 0,
                    onBottlesChanged: (bottles) => _onBottlesChanged(date, bottles),
                  ),
              ],
            ),
          ),
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Text(
                'Week total: ${_weekTotalLitres.toStringAsFixed(1)} L',
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

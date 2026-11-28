import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/menstrual_cycle.dart';

/// Persists the logged menstrual cycles across app restarts.
class MenstrualCycleRepository {
  const MenstrualCycleRepository();

  static const _key = 'menstrual_cycles';

  String keyFor(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<List<MenstrualCycle>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List;
    final cycles = list
        .map((item) => MenstrualCycle.fromJson(item as Map<String, dynamic>))
        .toList();
    cycles.sort((a, b) => a.startDate.compareTo(b.startDate));
    return cycles;
  }

  Future<void> save(List<MenstrualCycle> cycles) async {
    final prefs = await SharedPreferences.getInstance();
    final sorted = [...cycles]..sort((a, b) => a.startDate.compareTo(b.startDate));
    await prefs.setString(
      _key,
      jsonEncode(sorted.map((c) => c.toJson()).toList()),
    );
  }
}

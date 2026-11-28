import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/weekly_entry.dart';

/// Persists the 9-week body progress log, keyed by week index (0..8).
class WeeklyEntriesRepository {
  const WeeklyEntriesRepository();

  static const _key = 'weekly_entries';

  Future<Map<int, WeeklyEntry>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    final list = jsonDecode(raw) as List;
    final entries = <int, WeeklyEntry>{};
    for (final item in list) {
      final entry = WeeklyEntry.fromJson(item as Map<String, dynamic>);
      entries[entry.weekNumber - 1] = entry;
    }
    return entries;
  }

  Future<void> save(Map<int, WeeklyEntry> entries) async {
    final prefs = await SharedPreferences.getInstance();
    final list = entries.values.map((e) => e.toJson()).toList();
    await prefs.setString(_key, jsonEncode(list));
  }
}

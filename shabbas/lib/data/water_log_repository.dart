import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists bottles-drunk-per-day across the whole 9-week program,
/// keyed by an ISO date string (yyyy-MM-dd).
class WaterLogRepository {
  const WaterLogRepository();

  static const _key = 'water_log';

  String keyFor(DateTime date) =>
      '${date.year.toString().padLeft(4, '0')}-'
      '${date.month.toString().padLeft(2, '0')}-'
      '${date.day.toString().padLeft(2, '0')}';

  Future<Map<String, int>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((key, value) => MapEntry(key, value as int));
  }

  Future<void> save(Map<String, int> bottlesByDateKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(bottlesByDateKey));
  }
}

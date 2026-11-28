import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../models/medicine_reminder.dart';

/// Persists the medicine reminder list across app restarts.
class MedicineRepository {
  const MedicineRepository();

  static const _key = 'medicine_reminders';

  Future<List<MedicineReminder>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return [];
    final list = jsonDecode(raw) as List<dynamic>;
    return list
        .map((e) => MedicineReminder.fromJson(e as Map<String, dynamic>))
        .toList();
  }

  Future<void> save(List<MedicineReminder> reminders) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(
      _key,
      jsonEncode(reminders.map((r) => r.toJson()).toList()),
    );
  }
}

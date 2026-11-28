import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

/// Persists the meal-photo file path mapping across app restarts.
class MealPhotoRepository {
  const MealPhotoRepository();

  static const _key = 'meal_photos';

  Future<Map<String, String>> load() async {
    final prefs = await SharedPreferences.getInstance();
    final raw = prefs.getString(_key);
    if (raw == null) return {};
    final map = jsonDecode(raw) as Map<String, dynamic>;
    return map.map((key, value) => MapEntry(key, value as String));
  }

  Future<void> save(Map<String, String> pathsByKey) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(_key, jsonEncode(pathsByKey));
  }
}

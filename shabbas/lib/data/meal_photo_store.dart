/// Holds the food photo picked for each meal slot of each day across
/// the whole 9-week program, keyed by week + day index + meal label.
/// Pure in-memory storage, no UI; call [loadAll] to restore a
/// persisted snapshot and read [all] back out to persist it again.
class MealPhotoStore {
  final Map<String, String> _paths = {};

  String _key(int weekIndex, int dayIndex, String mealLabel) =>
      '$weekIndex|$dayIndex|$mealLabel';

  String? pathFor(int weekIndex, int dayIndex, String mealLabel) =>
      _paths[_key(weekIndex, dayIndex, mealLabel)];

  void set(int weekIndex, int dayIndex, String mealLabel, String path) {
    _paths[_key(weekIndex, dayIndex, mealLabel)] = path;
  }

  /// Clears only the photos belonging to [weekIndex] (used when that
  /// week's meals are reshuffled and the old photos no longer match).
  void clearWeek(int weekIndex) {
    _paths.removeWhere((key, _) => key.startsWith('$weekIndex|'));
  }

  void loadAll(Map<String, String> data) {
    _paths
      ..clear()
      ..addAll(data);
  }

  /// Snapshot of all stored paths, keyed the same way as [_key].
  Map<String, String> get all => Map.unmodifiable(_paths);
}

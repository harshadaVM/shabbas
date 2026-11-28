/// One day's chosen meal combination.
class DayMealPlan {
  final DateTime date;
  final String earlyMorning;
  final String breakfast;
  final String midMorning;
  final String lunch;
  final String midEvening;
  final String preDinner;
  final String dinner;
  final String atNight;

  const DayMealPlan({
    required this.date,
    required this.earlyMorning,
    required this.breakfast,
    required this.midMorning,
    required this.lunch,
    required this.midEvening,
    required this.preDinner,
    required this.dinner,
    required this.atNight,
  });

  List<MapEntry<String, String>> get entries => [
        MapEntry('Early Morning', earlyMorning),
        MapEntry('Breakfast', breakfast),
        MapEntry('Mid Morning', midMorning),
        MapEntry('Lunch', lunch),
        MapEntry('Mid Evening', midEvening),
        MapEntry('Pre-dinner', preDinner),
        MapEntry('Dinner', dinner),
        MapEntry('At Night', atNight),
      ];
}

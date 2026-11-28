import 'dart:math';

import '../models/day_meal_plan.dart';
import '../models/weighted_meal_option.dart';
import 'meal_plan_repository.dart';

/// Generates a week of concrete meal combinations from
/// [MealPlanRepository], distributing weighted options (breakfast,
/// lunch, dinner) across the 7 days in the exact counts the document
/// specifies, just in random order. Re-calling [generateWeek] (e.g. on
/// "Shuffle") produces a new random order while keeping those counts.
class MealPlanGenerator {
  final MealPlanRepository repository;
  final Random _random;

  MealPlanGenerator({
    this.repository = const MealPlanRepository(),
    Random? random,
  }) : _random = random ?? Random();

  List<DayMealPlan> generateWeek(DateTime monday) {
    final breakfasts = _shuffledAssignment(repository.breakfastOptions);
    final lunches = _shuffledAssignment(repository.lunchOptions);
    final dinners = _shuffledAssignment(repository.dinnerOptions);
    final midEvenings = _randomPicks(repository.midEveningOptions);

    return List.generate(7, (i) {
      return DayMealPlan(
        date: monday.add(Duration(days: i)),
        earlyMorning: repository.earlyMorning,
        breakfast: breakfasts[i],
        midMorning: repository.midMorning,
        lunch: lunches[i],
        midEvening: midEvenings[i],
        preDinner: repository.preDinner,
        dinner: dinners[i],
        atNight: repository.atNight,
      );
    });
  }

  /// Builds a 7-item list containing each option repeated `days` times,
  /// then shuffles the order so the weekly count still matches the
  /// document even after shuffling.
  List<String> _shuffledAssignment(List<WeightedMealOption> options) {
    final pool = <String>[
      for (final option in options) ...List.filled(option.days, option.text),
    ];
    pool.shuffle(_random);
    return pool;
  }

  List<String> _randomPicks(List<String> options) =>
      List.generate(7, (_) => options[_random.nextInt(options.length)]);
}

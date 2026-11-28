import '../models/day_meal_plan.dart';
import 'meal_plan_repository.dart';

/// Builds a deduplicated grocery list from a generated week of meals.
class GroceryListGenerator {
  final MealPlanRepository repository;

  const GroceryListGenerator({
    this.repository = const MealPlanRepository(),
  });

  List<String> fromWeek(List<DayMealPlan> week) {
    final catalog = repository.groceryCatalog;
    final items = <String>{};
    for (final day in week) {
      for (final meal in [
        day.earlyMorning,
        day.breakfast,
        day.midMorning,
        day.lunch,
        day.midEvening,
        day.preDinner,
        day.dinner,
        day.atNight,
      ]) {
        items.addAll(catalog[meal] ?? const []);
      }
    }
    final sorted = items.toList()..sort();
    return sorted;
  }
}

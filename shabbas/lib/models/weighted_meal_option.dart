/// A meal option from the document tagged with how many days per week
/// it should be used (e.g. "3 days: poha"), and the grocery items it
/// requires.
class WeightedMealOption {
  final String text;
  final int days;
  final List<String> groceryItems;

  const WeightedMealOption({
    required this.text,
    required this.days,
    this.groceryItems = const [],
  });
}

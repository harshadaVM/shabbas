import '../models/weighted_meal_option.dart';

const _teaOrCoffee = '1 cup tea / coffee with less sugar (optional)';

/// Raw meal content taken from the document. Nothing here is invented:
/// every string is a combination described in the plan, and every
/// `days` weight matches the counts the document assigns for that meal
/// (they always sum to 7, one per day of the week).
class MealPlanRepository {
  const MealPlanRepository();

  String get earlyMorning =>
      '1 glass luke warm water + 1 tsp ACV (apple cider vinegar)';

  String get midMorning => '5 soaked almonds + 1 fruit';

  String get preDinner => '1 glass chia seeds water (15 min before dinner)';

  String get atNight => '1 cup fennel tea';

  List<WeightedMealOption> get breakfastOptions => const [
        WeightedMealOption(
          days: 3,
          text: '$_teaOrCoffee + 2 size of CD besan / moong dal chilla + '
              'mint coriander chutney',
          groceryItems: [
            'Tea / coffee',
            'Besan or moong dal (for chilla)',
            'Mint & coriander (for chutney)',
          ],
        ),
        WeightedMealOption(
          days: 2,
          text: '$_teaOrCoffee + 1 bowl poha',
          groceryItems: ['Tea / coffee', 'Poha (flattened rice)'],
        ),
        WeightedMealOption(
          days: 2,
          text: '$_teaOrCoffee + 1 size of CD thalipeeth or sandwich + '
              'mint coriander chutney',
          groceryItems: [
            'Tea / coffee',
            'Thalipeeth flour or bread (for sandwich)',
            'Mint & coriander (for chutney)',
          ],
        ),
      ];

  List<WeightedMealOption> get lunchOptions => const [
        WeightedMealOption(
          days: 3,
          text: '1 bowl salad (only vegetable salad, no cream dressing) + '
              '1-2 jowar roti (size of CD) + 1 bowl sabzi (with less oil) + '
              '1 small katori dal',
          groceryItems: [
            'Vegetables (for salad)',
            'Jowar flour (for roti)',
            'Vegetables (for sabzi)',
            'Dal (any)',
          ],
        ),
        WeightedMealOption(
          days: 2,
          text: '2 vegetable stuffed paratha + 1 bowl salad + 100g curd / '
              '1 glass buttermilk',
          groceryItems: [
            'Wheat flour (for paratha)',
            'Vegetables (for paratha stuffing)',
            'Vegetables (for salad)',
            'Curd / buttermilk',
          ],
        ),
        WeightedMealOption(
          days: 2,
          text: '1 bowl daliya khichdi + 1 bowl salad + 100g curd / '
              '1 glass buttermilk',
          groceryItems: [
            'Daliya (broken wheat)',
            'Vegetables (for salad)',
            'Curd / buttermilk',
          ],
        ),
      ];

  List<WeightedMealOption> get dinnerOptions => const [
        WeightedMealOption(
          days: 3,
          text: '1 bowl cooked sabzi (avoid corn and potatoes) + 1 bowl '
              'salad + 1 katori dal (any) + 1 wheat oats mix phulka',
          groceryItems: [
            'Vegetables (for sabzi, no corn/potato)',
            'Vegetables (for salad)',
            'Dal (any)',
            'Wheat & oats (for phulka)',
          ],
        ),
        WeightedMealOption(
          days: 2,
          text: '1 bowl dalia pulav + 1 bowl salad',
          groceryItems: ['Daliya (broken wheat)', 'Vegetables (for salad)'],
        ),
        WeightedMealOption(
          days: 2,
          text: '1 bowl dal soup + 1 bowl stir fry veggies',
          groceryItems: ['Dal (for soup)', 'Vegetables (for stir fry)'],
        ),
      ];

  /// Mid Evening has no day-count split in the document (just "OR"
  /// choices), so any of these is valid on any day.
  List<String> get midEveningOptions => const [
        'Tea with 2 oats biscuits (optional)',
        'Fist full of roasted chana',
        '1 bowl of plain popcorn (no butter)',
      ];

  Map<String, List<String>> get _midEveningGroceryItems => const {
        'Tea with 2 oats biscuits (optional)': ['Tea', 'Oats biscuits'],
        'Fist full of roasted chana': ['Roasted chana'],
        '1 bowl of plain popcorn (no butter)': ['Popcorn kernels'],
      };

  List<String> get snackingOptions => const [
        '1 bowl popcorn',
        '1 bowl makhanas',
        '1 fruit',
        '1 glass buttermilk',
        'Nuts - 2 almonds or 3 walnut halves',
        '1 cucumber (salads)',
        '1 plain khakhra',
        '1 katori roasted chana',
        '1 bowl sukha bhel',
        '1 bowl jowar puffs',
      ];

  List<String> get sweetCravingOptions => const [
        '1 date',
        '1 fruit',
        '1 dry fruits ladoo',
        '1 oats ladoo',
        '2 pieces of dark chocolate',
      ];

  /// Maps every meal combination text to the grocery items it needs, so
  /// a grocery list can be built from any generated week without
  /// re-deriving ingredients from free text.
  Map<String, List<String>> get groceryCatalog => {
        earlyMorning: const ['Apple cider vinegar (ACV)'],
        midMorning: const ['Almonds', 'Fruit (any)'],
        preDinner: const ['Chia seeds'],
        atNight: const ['Fennel seeds (for tea)'],
        for (final option in breakfastOptions) option.text: option.groceryItems,
        for (final option in lunchOptions) option.text: option.groceryItems,
        for (final option in dinnerOptions) option.text: option.groceryItems,
        ..._midEveningGroceryItems,
      };
}

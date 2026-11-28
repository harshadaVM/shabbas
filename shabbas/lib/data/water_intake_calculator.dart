/// Pure logic for converting bottles drunk into total water intake (L).
class WaterIntakeCalculator {
  const WaterIntakeCalculator();

  double totalLitres({required double bottleCapacityLitre, required int bottles}) =>
      bottleCapacityLitre * bottles;
}

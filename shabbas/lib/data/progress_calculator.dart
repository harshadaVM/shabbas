/// Pure logic for weight-loss/gain progress tracking.
class ProgressCalculator {
  const ProgressCalculator();

  /// Fraction (0..1) of the journey from [startWeightKg] to
  /// [targetWeightKg] that [currentWeightKg] has covered.
  double progressFraction({
    required double startWeightKg,
    required double targetWeightKg,
    required double currentWeightKg,
  }) {
    final totalChange = startWeightKg - targetWeightKg;
    if (totalChange == 0) return 1;
    final achieved = startWeightKg - currentWeightKg;
    final fraction = achieved / totalChange;
    if (fraction.isNaN || fraction.isInfinite) return 0;
    return fraction.clamp(0.0, 1.0);
  }

  /// True ("on track" / green) if the move from [previousWeightKg] to
  /// [currentWeightKg] goes in the direction of [targetWeightKg].
  bool isOnTrack({
    required double previousWeightKg,
    required double currentWeightKg,
    required double targetWeightKg,
  }) {
    if (targetWeightKg < previousWeightKg) {
      return currentWeightKg <= previousWeightKg;
    }
    if (targetWeightKg > previousWeightKg) {
      return currentWeightKg >= previousWeightKg;
    }
    return (currentWeightKg - targetWeightKg).abs() <=
        (previousWeightKg - targetWeightKg).abs();
  }
}

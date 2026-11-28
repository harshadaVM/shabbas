/// Computes BMI from weight (kg) and height (ft/in), pure logic.
class BmiCalculator {
  const BmiCalculator();

  double calculate({
    required double weightKg,
    required int heightFeet,
    required int heightInches,
  }) {
    final totalInches = heightFeet * 12 + heightInches;
    if (totalInches <= 0 || weightKg <= 0) return 0;
    final heightM = totalInches * 0.0254;
    return weightKg / (heightM * heightM);
  }

  String category(double bmi) {
    if (bmi <= 0) return '—';
    if (bmi < 18.5) return 'Underweight';
    if (bmi < 25) return 'Normal';
    if (bmi < 30) return 'Overweight';
    return 'Obese';
  }
}

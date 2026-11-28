/// One week's logged weight and body measurements (inches).
class WeeklyEntry {
  final int weekNumber;
  final double weightKg;
  final double waistIn;
  final double chestIn;
  final double hipsIn;
  final double armsIn;
  final double thighsIn;

  const WeeklyEntry({
    required this.weekNumber,
    required this.weightKg,
    this.waistIn = 0,
    this.chestIn = 0,
    this.hipsIn = 0,
    this.armsIn = 0,
    this.thighsIn = 0,
  });

  Map<String, dynamic> toJson() => {
        'weekNumber': weekNumber,
        'weightKg': weightKg,
        'waistIn': waistIn,
        'chestIn': chestIn,
        'hipsIn': hipsIn,
        'armsIn': armsIn,
        'thighsIn': thighsIn,
      };

  factory WeeklyEntry.fromJson(Map<String, dynamic> json) => WeeklyEntry(
        weekNumber: json['weekNumber'] as int,
        weightKg: (json['weightKg'] as num).toDouble(),
        waistIn: (json['waistIn'] as num?)?.toDouble() ?? 0,
        chestIn: (json['chestIn'] as num?)?.toDouble() ?? 0,
        hipsIn: (json['hipsIn'] as num?)?.toDouble() ?? 0,
        armsIn: (json['armsIn'] as num?)?.toDouble() ?? 0,
        thighsIn: (json['thighsIn'] as num?)?.toDouble() ?? 0,
      );
}

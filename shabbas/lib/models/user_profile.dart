/// The one-time profile collected at first launch.
class UserProfile {
  final String name;
  final double startWeightKg;
  final int heightFeet;
  final int heightInches;
  final double targetWeightKg;
  final double bottleCapacityLitre;

  const UserProfile({
    required this.name,
    required this.startWeightKg,
    required this.heightFeet,
    required this.heightInches,
    required this.targetWeightKg,
    required this.bottleCapacityLitre,
  });

  UserProfile copyWith({
    String? name,
    double? startWeightKg,
    int? heightFeet,
    int? heightInches,
    double? targetWeightKg,
    double? bottleCapacityLitre,
  }) {
    return UserProfile(
      name: name ?? this.name,
      startWeightKg: startWeightKg ?? this.startWeightKg,
      heightFeet: heightFeet ?? this.heightFeet,
      heightInches: heightInches ?? this.heightInches,
      targetWeightKg: targetWeightKg ?? this.targetWeightKg,
      bottleCapacityLitre: bottleCapacityLitre ?? this.bottleCapacityLitre,
    );
  }

  Map<String, dynamic> toJson() => {
        'name': name,
        'startWeightKg': startWeightKg,
        'heightFeet': heightFeet,
        'heightInches': heightInches,
        'targetWeightKg': targetWeightKg,
        'bottleCapacityLitre': bottleCapacityLitre,
      };

  factory UserProfile.fromJson(Map<String, dynamic> json) => UserProfile(
        name: json['name'] as String,
        startWeightKg: (json['startWeightKg'] as num).toDouble(),
        heightFeet: json['heightFeet'] as int,
        heightInches: json['heightInches'] as int,
        targetWeightKg: (json['targetWeightKg'] as num).toDouble(),
        bottleCapacityLitre: (json['bottleCapacityLitre'] as num).toDouble(),
      );
}

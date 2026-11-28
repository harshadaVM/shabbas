/// One logged period: its start/end date and a free-text flow note for
/// each day in between (inclusive of both ends).
class MenstrualCycle {
  final DateTime startDate;
  final DateTime endDate;
  final Map<String, String> flowByDateKey;

  const MenstrualCycle({
    required this.startDate,
    required this.endDate,
    this.flowByDateKey = const {},
  });

  int get lengthInDays => endDate.difference(startDate).inDays + 1;

  /// Days from the end of this cycle to the start of [next], i.e. the
  /// gap between two consecutive periods.
  int gapBeforeNext(MenstrualCycle next) =>
      next.startDate.difference(endDate).inDays - 1;

  MenstrualCycle copyWith({Map<String, String>? flowByDateKey}) =>
      MenstrualCycle(
        startDate: startDate,
        endDate: endDate,
        flowByDateKey: flowByDateKey ?? this.flowByDateKey,
      );

  Map<String, dynamic> toJson() => {
        'startDate': startDate.toIso8601String(),
        'endDate': endDate.toIso8601String(),
        'flowByDateKey': flowByDateKey,
      };

  factory MenstrualCycle.fromJson(Map<String, dynamic> json) =>
      MenstrualCycle(
        startDate: DateTime.parse(json['startDate'] as String),
        endDate: DateTime.parse(json['endDate'] as String),
        flowByDateKey: Map<String, String>.from(
          json['flowByDateKey'] as Map? ?? const {},
        ),
      );
}

/// The fixed 9-week program calendar, starting Monday 30 Nov 2026.
/// Every screen navigates weeks relative to this, not to "today".
class ProgramCalendar {
  ProgramCalendar._();

  static final DateTime startDate = DateTime(2026, 11, 30);
  static const int totalWeeks = 9;

  static DateTime mondayForWeek(int weekIndex) =>
      startDate.add(Duration(days: weekIndex * 7));

  static DateTime sundayForWeek(int weekIndex) =>
      mondayForWeek(weekIndex).add(const Duration(days: 6));

  /// The week index (0..totalWeeks-1) containing [date], clamped to the
  /// program's range so a date before/after the program still resolves
  /// to the nearest valid week.
  static int weekIndexForDate(DateTime date) {
    final day = DateTime(date.year, date.month, date.day);
    final diff = day.difference(startDate).inDays;
    final index = (diff / 7).floor();
    return index.clamp(0, totalWeeks - 1);
  }
}

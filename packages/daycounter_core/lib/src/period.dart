import 'calendar_date.dart';

/// A span written as whole years, months and days.
final class Period {
  /// Creates a period.
  const Period(this.years, this.months, this.days);

  /// The span between two dates, in either order.
  ///
  /// Months are counted from the earlier date. Where a month is too short for
  /// that day, its last day completes the month: 31 January to 28 February
  /// 2025 is one month.
  factory Period.between(CalendarDate first, CalendarDate second) {
    final reversed = second.isBefore(first);
    final from = reversed ? second : first;
    final to = reversed ? first : second;
    var months = (to.year - from.year) * 12 + to.month - from.month;
    if (from.addMonths(months).isAfter(to)) months--;
    return Period(
      months ~/ 12,
      months % 12,
      from.addMonths(months).daysUntil(to),
    );
  }

  /// Whole years.
  final int years;

  /// Whole months beyond [years], 0 to 11.
  final int months;

  /// Days beyond [months].
  final int days;

  @override
  bool operator ==(Object other) =>
      other is Period &&
      other.years == years &&
      other.months == months &&
      other.days == days;

  @override
  int get hashCode => Object.hash(years, months, days);

  @override
  String toString() => '${years}y ${months}m ${days}d';
}

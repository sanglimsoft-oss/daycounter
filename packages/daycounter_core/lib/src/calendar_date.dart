final _isoDate = RegExp(r'^(\d{4})-(\d\d)-(\d\d)$');

/// A day on the calendar, without a time of day or a time zone.
///
/// Arithmetic runs on UTC dates, so daylight saving never changes a count.
final class CalendarDate implements Comparable<CalendarDate> {
  /// Creates a date; throws an [ArgumentError] if the day does not exist.
  factory CalendarDate(int year, int month, int day) {
    RangeError.checkValueInInterval(year, 1, 9999, 'year');
    final date = DateTime.utc(year, month, day);
    if (date.year != year || date.month != month || date.day != day) {
      throw ArgumentError('No such date: $year-$month-$day');
    }
    return CalendarDate._(year, month, day);
  }

  const CalendarDate._(this.year, this.month, this.day);

  /// The date shown by the clock fields of [time].
  ///
  /// Pass a local time to get the user's date.
  factory CalendarDate.of(DateTime time) =>
      CalendarDate(time.year, time.month, time.day);

  /// Reads `YYYY-MM-DD`; throws a [FormatException] otherwise.
  factory CalendarDate.parse(String text) {
    final match = _isoDate.firstMatch(text);
    if (match != null) {
      try {
        return CalendarDate(
          int.parse(match[1]!),
          int.parse(match[2]!),
          int.parse(match[3]!),
        );
      } on ArgumentError {
        // Reported below as bad input.
      }
    }
    throw FormatException('Invalid date: $text');
  }

  /// The year.
  final int year;

  /// The month, 1 to 12.
  final int month;

  /// The day of the month, starting at 1.
  final int day;

  /// Days from this date to [other], negative if [other] is earlier.
  int daysUntil(CalendarDate other) => other._utc.difference(_utc).inDays;

  /// The date [days] after this one (before it when negative).
  CalendarDate addDays(int days) =>
      CalendarDate.of(DateTime.utc(year, month, day + days));

  /// The same day [months] later, or the month's last day if it is shorter.
  CalendarDate addMonths(int months) {
    final first = DateTime.utc(year, month + months);
    final last = DateTime.utc(first.year, first.month + 1, 0).day;
    return CalendarDate(first.year, first.month, day < last ? day : last);
  }

  /// The same day [years] later; 29 February becomes 28 in common years.
  CalendarDate addYears(int years) => addMonths(12 * years);

  /// Whether this date is earlier than [other].
  bool isBefore(CalendarDate other) => compareTo(other) < 0;

  /// Whether this date is later than [other].
  bool isAfter(CalendarDate other) => compareTo(other) > 0;

  @override
  int compareTo(CalendarDate other) => _utc.compareTo(other._utc);

  @override
  bool operator ==(Object other) =>
      other is CalendarDate &&
      other.year == year &&
      other.month == month &&
      other.day == day;

  @override
  int get hashCode => Object.hash(year, month, day);

  @override
  String toString() => '${year.toString().padLeft(4, '0')}-'
      '${month.toString().padLeft(2, '0')}-'
      '${day.toString().padLeft(2, '0')}';

  DateTime get _utc => DateTime.utc(year, month, day);
}

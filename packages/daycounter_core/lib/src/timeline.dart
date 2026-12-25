import 'calendar_date.dart';
import 'counter_item.dart';
import 'counting.dart';

/// What a widget shows on one date.
final class TimelineEntry {
  /// Creates an entry.
  const TimelineEntry(this.date, this.number, this.label);

  /// The day the entry is valid.
  final CalendarDate date;

  /// The result of [countDays] on that day.
  final int number;

  /// The result of [dDayLabel] on that day.
  final String label;

  /// The JSON form, for handing to a native widget.
  Map<String, Object?> toJson() => {
        'date': date.toString(),
        'number': number,
        'label': label,
      };

  @override
  bool operator ==(Object other) =>
      other is TimelineEntry &&
      other.date == date &&
      other.number == number &&
      other.label == label;

  @override
  int get hashCode => Object.hash(date, number, label);

  @override
  String toString() => 'TimelineEntry($date, $number, $label)';
}

/// Entries for [length] days starting at [today].
///
/// Lets a widget change at midnight without running the app.
List<TimelineEntry> widgetTimeline(
  CounterItem item,
  CalendarDate today, {
  int length = 30,
}) {
  RangeError.checkValueInInterval(length, 1, 366, 'length');
  return [
    for (var i = 0; i < length; i++) _entry(item, today.addDays(i)),
  ];
}

TimelineEntry _entry(CounterItem item, CalendarDate date) =>
    TimelineEntry(date, countDays(item, date), dDayLabel(item, date));

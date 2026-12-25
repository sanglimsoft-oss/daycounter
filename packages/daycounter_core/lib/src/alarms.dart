import 'calendar_date.dart';
import 'counter_item.dart';
import 'counting.dart';

/// A date on which an item asks for a notification.
final class Alarm {
  /// Creates an alarm.
  const Alarm(this.date, this.days);

  /// The day to notify.
  final CalendarDate date;

  /// The entry of [CounterItem.alarmDays] that falls on [date].
  final int days;

  @override
  bool operator ==(Object other) =>
      other is Alarm && other.date == date && other.days == days;

  @override
  int get hashCode => Object.hash(date, days);

  @override
  String toString() => 'Alarm($date, $days)';
}

/// The earliest alarm of [item] on or after [today], or `null` if none is left.
Alarm? nextAlarm(CounterItem item, CalendarDate today) {
  Alarm? best;
  for (final days in item.alarmDays) {
    final date = _nextDate(item, days, today);
    if (date != null && (best == null || date.isBefore(best.date))) {
      best = Alarm(date, days);
    }
  }
  return best;
}

CalendarDate? _nextDate(CounterItem item, int days, CalendarDate today) {
  if (item.kind == CounterKind.since) {
    final date = item.date.addDays(item.countStartDay ? days - 1 : days);
    return date.isBefore(today) ? null : date;
  }
  var target = effectiveDate(item, today);
  var date = target.addDays(-days);
  if (!item.repeatsYearly) return date.isBefore(today) ? null : date;
  // A long lead time may belong to a target one or more years ahead.
  var years = target.year - item.date.year;
  while (date.isBefore(today)) {
    target = item.date.addYears(++years);
    date = target.addDays(-days);
  }
  return date;
}

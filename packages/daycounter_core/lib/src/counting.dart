import 'calendar_date.dart';
import 'counter_item.dart';

/// The first yearly return of [anchor] on or after [today].
///
/// Never earlier than [anchor] itself. A 29 February anchor falls on the 28th
/// in common years.
CalendarDate nextYearly(CalendarDate anchor, CalendarDate today) {
  if (!anchor.isBefore(today)) return anchor;
  final candidate = anchor.addYears(today.year - anchor.year);
  return candidate.isBefore(today)
      ? anchor.addYears(today.year - anchor.year + 1)
      : candidate;
}

/// The date [item] counts toward or from, as seen on [today].
CalendarDate effectiveDate(CounterItem item, CalendarDate today) =>
    item.repeatsYearly ? nextYearly(item.date, today) : item.date;

/// The number to show for [item] on [today].
///
/// For `since` items, the days elapsed (plus one with
/// [CounterItem.countStartDay] once the date is reached). For `until` items,
/// the days left. Negative when a `since` date is still ahead or an `until`
/// date has passed.
int countDays(CounterItem item, CalendarDate today) {
  if (item.kind == CounterKind.until) {
    return today.daysUntil(effectiveDate(item, today));
  }
  final days = item.date.daysUntil(today);
  return item.countStartDay && days >= 0 ? days + 1 : days;
}

/// A D-day label: `D-3`, `D-Day` or `D+3`.
String dDayLabel(CounterItem item, CalendarDate today) {
  final number = countDays(item, today);
  if (item.kind == CounterKind.since) {
    return number < 0 ? 'D-${-number}' : 'D+$number';
  }
  if (number == 0) return 'D-Day';
  return number > 0 ? 'D-$number' : 'D+${-number}';
}

import 'calendar_date.dart';
import 'counter_item.dart';

/// A round number a `since` item is going to reach.
final class Milestone {
  /// Creates a milestone.
  const Milestone(this.date, {this.days, this.years});

  /// The day it is reached.
  final CalendarDate date;

  /// The shown day number (a multiple of 100), or null for an anniversary.
  final int? days;

  /// The anniversary number, or null for a day milestone.
  final int? years;

  @override
  bool operator ==(Object other) =>
      other is Milestone &&
      other.date == date &&
      other.days == days &&
      other.years == years;

  @override
  int get hashCode => Object.hash(date, days, years);

  @override
  String toString() => 'Milestone($date, days: $days, years: $years)';
}

/// The next [count] 100-day marks and yearly anniversaries of [item] from
/// [today] on, nearest first. Empty for `until` items.
///
/// Day numbers match [countDays], so [CounterItem.countStartDay] is honoured.
List<Milestone> upcomingMilestones(
  CounterItem item,
  CalendarDate today, {
  int count = 5,
}) {
  if (item.kind != CounterKind.since) return const [];
  final offset = item.countStartDay ? 1 : 0;
  final elapsed = item.date.daysUntil(today);
  final passed = elapsed < 0 ? 0 : elapsed;
  // The first multiple of 100 that falls on or after today.
  var hundreds = (passed + offset + 99) ~/ 100;
  if (hundreds < 1) hundreds = 1;
  var years = today.year - item.date.year;
  if (years < 1) years = 1;
  if (item.date.addYears(years).isBefore(today)) years++;
  final all = [
    for (var i = 0; i < count; i++) ...[
      Milestone(
        item.date.addDays((hundreds + i) * 100 - offset),
        days: (hundreds + i) * 100,
      ),
      Milestone(item.date.addYears(years + i), years: years + i),
    ],
  ]..sort((a, b) => a.date.compareTo(b.date));
  return all.take(count).toList();
}
